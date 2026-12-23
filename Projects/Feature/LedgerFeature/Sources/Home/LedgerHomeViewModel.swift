import Foundation
import Observation

import BudgetDomain
import FoundationExtension
import TransactionDomain

// MARK: - LedgerHomeViewModel

/// 홈 화면의 상태. 선택 날짜를 한 곳에서 들고, 캘린더·일일 내역·상단 연월이 모두 이 값을 따른다.
@MainActor
@Observable
public final class LedgerHomeViewModel {

    // MARK: 공통

    /// 선택한 날짜(0시). 처음엔 오늘이다.
    private(set) var selectedDate: Date

    /// 오늘(0시). 미래 날짜를 가리는 기준이다. 날짜가 바뀌면 `updateToday(now:)`로 갱신한다.
    private(set) var today: Date

    /// 고를 수 있는 가장 이른 날(최소 지원 연도 1월 1일 0시). 이보다 앞 날짜는 고를 수 없다.
    private let firstSupportedDay: Date

    /// 접힌 캘린더가 넘겨 볼 수 있는 주들의 일요일(0시). 최소 지원 연도 1월 1일이 있는 주부터 오늘이 있는 주까지.
    private(set) var pageableWeekStarts: [Date]

    // MARK: 캘린더

    /// 캘린더를 한 달 전체로 펼쳤는지. 접혀 있으면 선택 날짜가 있는 주만 보인다.
    private(set) var isExpanded = false

    /// 지금까지 불러온 날짜별 요약과 달성 여부. 키는 그날 0시다. 아직 못 불러온 날은 없다.
    private(set) var achievementByDate: [Date: DailyAchievement] = [:]

    /// 한 달 하루하루의 달성 결과를 가져오는 곳.
    @ObservationIgnored private let fetchDailyAchievements: any FetchDailyAchievementsUseCase

    /// 달성 결과 조회마다 새로 매기는 번호. 조회가 겹쳤을 때 어느 응답이 최신인지 가리려고 둔다.
    /// 먼저 시작한 조회가 늦게 끝나면 이전 값으로 덮어쓰기 때문이다(스와이프를 빠르게 하거나 `refresh()`가 겹칠 때).
    @ObservationIgnored private var achievementsRequestID = 0

    /// 달마다 그 달을 마지막으로 조회한 요청 번호. 조회 한 번이 여러 달을 가져오므로,
    /// 응답이 오면 달마다 이 번호와 비교해 그 달을 더 나중에 조회한 요청이 있는 달만 버린다.
    @ObservationIgnored private var latestAchievementsRequestIDByMonth: [DateComponents: Int] = [:]

    // MARK: 일일 내역

    /// 지금까지 불러온 내역. 키는 연월이다. 아직 못 불러온 달은 키가 없고, 불러왔는데 내역이 없는 달은 빈 배열이다.
    /// 받은 달을 들고 있어서 같은 달 안에서는 날짜를 바꾸자마자 그날 내역이 보인다.
    private var transactionsByMonth: [DateComponents: [CategorizedTransaction]] = [:]

    /// 마지막 내역 조회가 실패한 달. 그 달을 다시 조회하기 시작하면 빠진다.
    private var failedTransactionMonths: Set<DateComponents> = []

    /// 달마다 마지막으로 시작한 내역 조회의 번호. 같은 달을 다시 조회했을 때 늦게 끝난 이전 조회의 응답을 버리는 데 쓴다.
    @ObservationIgnored private var transactionsRequestIDByMonth: [DateComponents: Int] = [:]

    /// 한 달의 내역을 가져오는 곳.
    @ObservationIgnored private let fetchMonthlyTransactions: any FetchMonthlyTransactionsUseCase

    /// 홈 상태를 만든다. `now`는 오늘을 정하는 기준이다.
    public init(
        fetchDailyAchievements: any FetchDailyAchievementsUseCase,
        fetchMonthlyTransactions: any FetchMonthlyTransactionsUseCase,
        now: Date = Date()
    ) {
        self.fetchDailyAchievements = fetchDailyAchievements
        self.fetchMonthlyTransactions = fetchMonthlyTransactions

        let today = Calendar.gregorian.startOfDay(for: now)
        let firstSupportedDay = Calendar.gregorian.date(from: DateComponents(
            year: LedgerPolicy.minimumSupportedYear,
            month: 1,
            day: 1
        )) ?? today
        self.today = today
        self.selectedDate = today
        self.firstSupportedDay = firstSupportedDay
        self.pageableWeekStarts = Self.weekStarts(from: firstSupportedDay, to: today)
    }

    /// `start`가 있는 주부터 `end`가 있는 주까지 각 주의 일요일(0시).
    private static func weekStarts(from start: Date, to end: Date) -> [Date] {
        let firstWeekStart = MonthGrid.startOfWeek(containing: start)
        let lastWeekStart = MonthGrid.startOfWeek(containing: end)
        return Array(
            sequence(first: firstWeekStart) { Calendar.gregorian.date(byAdding: .day, value: 7, to: $0) }
                .prefix { $0 <= lastWeekStart }
        )
    }
}

// MARK: - 공통

extension LedgerHomeViewModel {

    /// 선택 날짜가 속한 연도.
    var displayedYear: Int { Calendar.gregorian.component(.year, from: self.selectedDate) }

    /// 선택 날짜가 속한 달.
    var displayedMonth: Int { Calendar.gregorian.component(.month, from: self.selectedDate) }

    /// 선택 날짜의 내역이나 달성 결과 중 아직 못 불러온 게 있으면 불러온다. 화면이 나타날 때마다 뷰가 부른다.
    /// 지난번 조회가 실패했거나 중간에 취소됐으면 다시 불러오고, 둘 다 있으면 아무것도 하지 않는다.
    func loadIfNeeded() async {
        guard self.transactionsByMonth[self.month(of: self.selectedDate)] == nil
            || self.dailyAchievement(on: self.selectedDate) == nil else {
            return
        }

        await self.reloadForSelectedDate()
    }

    /// 날짜가 바뀌었을 때 뷰가 부른다. 오늘과 넘겨 볼 수 있는 주를 `now` 기준으로 다시 정한다. 선택 날짜는 그대로 둔다.
    func updateToday(now: Date = Date()) {
        let today = Calendar.gregorian.startOfDay(for: now)
        guard today != self.today else {
            return
        }

        self.today = today
        self.pageableWeekStarts = Self.weekStarts(from: self.firstSupportedDay, to: today)
    }

    /// 지금 보이는 달과 내역을 다시 불러온다.
    /// 내역을 추가·수정·삭제한 화면이 저장 콜백에서 부르고, 내역을 불러오지 못했을 때 "다시 시도" 버튼도 부른다.
    public func refresh() async {
        await self.reloadForSelectedDate()
    }

    /// 선택 날짜 기준으로 캘린더의 달성 결과와 일일 내역을 동시에 다시 불러온다.
    private func reloadForSelectedDate() async {
        let date = self.selectedDate

        async let achievements: Void = self.fetchAchievements(aroundWeekContaining: date)
        async let transactions: Void = self.fetchTransactions(inMonthOf: date)
        _ = await (achievements, transactions)
    }
}

// MARK: - 캘린더

extension LedgerHomeViewModel {

    /// 캘린더에 그릴 주들. 한 주는 일요일부터 토요일까지 7칸이다.
    /// - 접었을 때: 선택 날짜가 있는 주 하나. 앞뒤 달 날짜까지 7칸을 모두 채운다.
    /// - 펼쳤을 때: 그 달의 모든 주. 그 달이 아닌 칸은 `nil`이고, 뷰가 빈칸으로 그린다.
    ///   `nil`은 펼쳤을 때만 생긴다.
    var visibleWeeks: [[Date?]] {
        guard self.isExpanded else {
            return [MonthGrid.week(containing: self.selectedDate)]
        }

        return MonthGrid(year: self.displayedYear, month: self.displayedMonth).weeks
    }

    /// 오늘이 속한 연도.
    var currentYear: Int { Calendar.gregorian.component(.year, from: self.today) }

    /// 오늘이 속한 달.
    var currentMonth: Int { Calendar.gregorian.component(.month, from: self.today) }

    /// 선택 날짜가 있는 주의 일요일(0시).
    var selectedWeekStart: Date {
        MonthGrid.startOfWeek(containing: self.selectedDate)
    }

    /// 이전 주로 넘길 수 있는지. 최소 지원 연도의 첫 주에서는 넘길 수 없다.
    var canMoveToPreviousWeek: Bool {
        guard let firstWeekStart = self.pageableWeekStarts.first else {
            return false
        }

        return self.selectedWeekStart > firstWeekStart
    }

    /// 다음 주로 넘길 수 있는지. 오늘이 있는 주에서는 넘길 수 없다.
    var canMoveToNextWeek: Bool {
        self.selectedWeekStart < MonthGrid.startOfWeek(containing: self.today)
    }

    /// `date`가 오늘 이후인지. 미래 날짜는 고를 수 없다.
    func isFuture(_ date: Date) -> Bool {
        date > self.today
    }

    /// `date`의 하루 요약과 달성 여부. 불러오기 전이면 `nil`.
    func dailyAchievement(on date: Date) -> DailyAchievement? {
        self.achievementByDate[Calendar.gregorian.startOfDay(for: date)]
    }

    /// `weekStart`부터 시작하는 주의 같은 요일로 옮긴다. 미래로는 가지 않고 오늘에서, 과거로는 최소 지원 연도 1월 1일에서 멈춘다.
    func moveToWeek(startingOn weekStart: Date) async {
        let currentWeekStart = self.selectedWeekStart
        guard weekStart != currentWeekStart else {
            return
        }

        let weekdayOffset = Calendar.gregorian.dateComponents([.day], from: currentWeekStart, to: self.selectedDate)
            .day ?? 0
        guard let moved = Calendar.gregorian.date(byAdding: .day, value: weekdayOffset, to: weekStart) else {
            return
        }

        self.selectedDate = min(max(moved, self.firstSupportedDay), self.today)
        await self.reloadForSelectedDate()
    }

    /// `date`를 선택 날짜로 바꾼다. 미래 날짜와 최소 지원 연도 이전 날짜는 고를 수 없다.
    func selectDate(_ date: Date) async {
        guard !self.isFuture(date),
              date >= self.firstSupportedDay,
              !Calendar.gregorian.isDate(date, inSameDayAs: self.selectedDate) else {
            return
        }

        self.selectedDate = date
        await self.reloadForSelectedDate()
    }

    /// `year`년 `month`월로 옮긴다. 이번 달이면 오늘, 지난 달이면 그 달 1일을 고른다. 미래 달과 최소 지원 연도 이전은 무시한다.
    func selectMonth(year: Int, month: Int) async {
        guard year >= LedgerPolicy.minimumSupportedYear, (year, month) <= (self.currentYear, self.currentMonth) else {
            return
        }

        if (year, month) == (self.currentYear, self.currentMonth) {
            await self.selectDate(self.today)
        } else if let firstDay = Calendar.gregorian.date(from: DateComponents(year: year, month: month, day: 1)) {
            await self.selectDate(firstDay)
        }
    }

    /// 캘린더를 펼치거나 접는다.
    func toggleExpansion() {
        self.isExpanded.toggle()
    }

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들의 달성 결과를 불러와 날짜별로 덮어쓴다.
    /// 앞뒤 주는 스와이프하는 동안 옆 주 금액이 비어 보이지 않게 미리 받는다. 펼친 달력의 달도 이 안에 든다.
    /// 실패한 달과, 그 사이 더 나중에 시작한 조회가 있는 달은 덮어쓰지 않는다. 추후 오류 디자인 나오면 추가 필요.
    private func fetchAchievements(aroundWeekContaining date: Date) async {
        let months = self.months(aroundWeekContaining: date)
        let fetchDailyAchievements = self.fetchDailyAchievements

        self.achievementsRequestID += 1
        let requestID = self.achievementsRequestID
        for month in months {
            self.latestAchievementsRequestIDByMonth[DateComponents(year: month.year, month: month.month)] = requestID
        }

        let results = await withTaskGroup(of: (year: Int, month: Int, days: [DailyAchievement]?).self) { group in
            for month in months {
                group.addTask {
                    let days = try? await fetchDailyAchievements.execute(year: month.year, month: month.month)
                    return (month.year, month.month, days)
                }
            }

            var results: [(year: Int, month: Int, days: [DailyAchievement]?)] = []
            for await result in group {
                results.append(result)
            }

            return results
        }

        for result in results {
            // 그 사이 같은 달을 더 나중에 조회했다면 그 결과를 남긴다.
            let month = DateComponents(year: result.year, month: result.month)
            guard self.latestAchievementsRequestIDByMonth[month] == requestID else {
                continue
            }

            for day in result.days ?? [] {
                self.achievementByDate[Calendar.gregorian.startOfDay(for: day.date)] = day
            }
        }
    }

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들. 보통 하나, 달이 바뀌는 곳에서는 둘이다.
    private func months(aroundWeekContaining date: Date) -> [(year: Int, month: Int)] {
        var result: [(year: Int, month: Int)] = []
        let days = (-1 ... 1).flatMap { offset in
            Calendar.gregorian.date(byAdding: .day, value: offset * 7, to: date)
                .map { MonthGrid.week(containing: $0) } ?? []
        }

        for day in days {
            let components = Calendar.gregorian.dateComponents([.year, .month], from: day)
            guard let year = components.year, let month = components.month else {
                continue
            }

            if !result.contains(where: { $0 == (year, month) }) {
                result.append((year, month))
            }
        }

        return result
    }
}

// MARK: - 일일 내역

extension LedgerHomeViewModel {

    /// 선택 날짜의 내역 카드가 무엇을 보여 줄지. 이미 불러온 달이면 다시 조회하는 중이거나 그 조회가 실패해도 `loaded`다.
    var transactionsLoadState: TransactionsLoadState {
        let month = self.month(of: self.selectedDate)

        if let monthlyTransactions = self.transactionsByMonth[month] {
            let transactions = monthlyTransactions
                .filter { Calendar.gregorian.isDate($0.transaction.date, inSameDayAs: self.selectedDate) }
            return .loaded(
                expenses: transactions.filter { $0.type == .expense },
                incomes: transactions.filter { $0.type == .income }
            )
        }

        return self.failedTransactionMonths.contains(month) ? .failed : .loading
    }

    /// `date`가 속한 달의 내역을 불러와 그 달을 통째로 바꾼다. 응답이 왔을 때 같은 달을 더 나중에 조회했다면 버린다.
    /// 실패하면 들고 있던 값을 그대로 둔다. 화면이 사라져 조회가 취소된 것은 실패로 치지 않고, 다시 나타날 때 `loadIfNeeded()`가 불러온다.
    private func fetchTransactions(inMonthOf date: Date) async {
        // TODO: 이미 받은 달도 날짜를 누를 때마다 다시 조회해서 같은 요청이 겹친다. 요청 번호는 겹친 응답을 가리려고 둔 것이다.
        // 이미 받았거나 받는 중인 달은 조회하지 않게 바꾸고, 요청 번호를 없앤다.
        let month = self.month(of: date)
        guard let year = month.year, let monthNumber = month.month else {
            return
        }

        let requestID = self.transactionsRequestIDByMonth[month, default: 0] + 1
        self.transactionsRequestIDByMonth[month] = requestID
        self.failedTransactionMonths.remove(month)

        let fetched = try? await self.fetchMonthlyTransactions.execute(year: year, month: monthNumber)
        guard requestID == self.transactionsRequestIDByMonth[month] else {
            return
        }

        guard let fetched else {
            if !Task.isCancelled {
                self.failedTransactionMonths.insert(month)
            }

            return
        }

        self.transactionsByMonth[month] = fetched
    }

    /// `date`가 속한 연월. 달마다 들고 있는 값의 키로 쓴다.
    private func month(of date: Date) -> DateComponents {
        Calendar.gregorian.dateComponents([.year, .month], from: date)
    }
}

// MARK: - TransactionsLoadState

/// 선택 날짜의 내역을 어디까지 불러왔는지. 내역은 불러왔을 때만 들어 있다.
enum TransactionsLoadState {

    /// 그 달을 아직 불러오지 못했다. 처음 불러오는 중이다.
    case loading

    /// 그 달을 불러왔다. 그날의 지출과 수입 내역이고, 내역이 없는 날이면 둘 다 빈 배열이다.
    case loaded(expenses: [CategorizedTransaction], incomes: [CategorizedTransaction])

    /// 그 달을 한 번도 불러오지 못했고 마지막 조회가 실패했다.
    case failed
}
