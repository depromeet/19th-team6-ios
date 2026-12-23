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

    /// 지금 달성 결과를 불러오는 중인 달. 응답이 오기 전에 같은 달을 또 조회하지 않게 한다.
    @ObservationIgnored private var loadingAchievementMonths: Set<DateComponents> = []

    // MARK: 일일 내역

    /// 지금까지 불러온 내역. 키는 연월이다. 아직 못 불러온 달은 키가 없고, 불러왔는데 내역이 없는 달은 빈 배열이다.
    /// 받은 달을 들고 있어서 같은 달 안에서는 날짜를 바꾸자마자 그날 내역이 보인다.
    private var transactionsByMonth: [DateComponents: [CategorizedTransaction]] = [:]

    /// 마지막 내역 조회가 실패한 달. 그 달을 다시 조회하기 시작하면 빠진다.
    private var failedTransactionMonths: Set<DateComponents> = []

    /// 지금 내역을 불러오는 중인 달. 응답이 오기 전에 같은 달을 또 조회하지 않게 한다.
    @ObservationIgnored private var loadingTransactionMonths: Set<DateComponents> = []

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

    /// 선택 날짜의 화면에 필요한 달성 결과와 내역 중 아직 못 불러온 달만 동시에 불러온다. 이미 불러왔거나 불러오는 중인 달은 다시 조회하지 않는다.
    /// 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부르고, 선택 날짜를 바꾼 뒤에도 부른다. 실패한 달은 여기서 다시 불러온다.
    func loadIfNeeded() async {
        let date = self.selectedDate

        // 받는 중에 화면을 나가 뷰의 작업이 취소돼도 조회는 마저 끝나도록 따로 띄운다.
        await Task {
            async let achievements: Void = self.fetchMissingAchievements(aroundWeekContaining: date)
            async let transactions: Void = self.fetchMissingTransactions(inMonthOf: date)
            _ = await (achievements, transactions)
        }.value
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
        await self.loadIfNeeded()
    }

    /// `date`를 선택 날짜로 바꾼다. 미래 날짜와 최소 지원 연도 이전 날짜는 고를 수 없다.
    func selectDate(_ date: Date) async {
        guard !self.isFuture(date),
              date >= self.firstSupportedDay,
              !Calendar.gregorian.isDate(date, inSameDayAs: self.selectedDate) else {
            return
        }

        self.selectedDate = date
        await self.loadIfNeeded()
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

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들 중 아직 못 불러온 달의 달성 결과를 불러와 날짜별로 넣는다.
    /// 앞뒤 주는 스와이프하는 동안 옆 주 금액이 비어 보이지 않게 미리 받는다. 펼친 달력의 달도 이 안에 든다.
    /// 실패한 달은 넣지 않는다. 추후 오류 디자인 나오면 추가 필요.
    private func fetchMissingAchievements(aroundWeekContaining date: Date) async {
        let months = self.months(aroundWeekContaining: date)
            .filter {
                !self.hasAchievements(year: $0.year, month: $0.month)
                    && !self.loadingAchievementMonths.contains(DateComponents(year: $0.year, month: $0.month))
            }
        guard !months.isEmpty else {
            return
        }

        let fetchDailyAchievements = self.fetchDailyAchievements

        for month in months {
            self.loadingAchievementMonths.insert(DateComponents(year: month.year, month: month.month))
        }

        await withTaskGroup(of: (year: Int, month: Int, days: [DailyAchievement]?).self) { group in
            for month in months {
                group.addTask {
                    let days = try? await fetchDailyAchievements.execute(year: month.year, month: month.month)
                    return (month.year, month.month, days)
                }
            }

            // 한 달이 늦어도 먼저 온 달은 바로 보이도록 도착하는 대로 넣는다.
            for await result in group {
                self.loadingAchievementMonths.remove(DateComponents(year: result.year, month: result.month))

                for day in result.days ?? [] {
                    self.achievementByDate[Calendar.gregorian.startOfDay(for: day.date)] = day
                }
            }
        }
    }

    /// 그 달의 달성 결과를 불러왔는지. 한 달은 1일부터 말일까지 한 번에 들어오므로 1일만 본다.
    private func hasAchievements(year: Int, month: Int) -> Bool {
        Calendar.gregorian.date(from: DateComponents(year: year, month: month, day: 1))
            .flatMap { self.dailyAchievement(on: $0) } != nil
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

    /// 선택 날짜의 내역 카드가 무엇을 보여 줄지. 이미 불러온 달이면 늘 `loaded`다.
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

    /// `date`가 속한 달의 내역을 아직 못 불러왔고 불러오는 중도 아니면 불러온다.
    private func fetchMissingTransactions(inMonthOf date: Date) async {
        let month = self.month(of: date)
        guard self.transactionsByMonth[month] == nil, !self.loadingTransactionMonths.contains(month),
              let year = month.year, let monthNumber = month.month else {
            return
        }

        self.loadingTransactionMonths.insert(month)
        self.failedTransactionMonths.remove(month)

        let fetched = try? await self.fetchMonthlyTransactions.execute(year: year, month: monthNumber)
        self.loadingTransactionMonths.remove(month)

        if let fetched {
            self.transactionsByMonth[month] = fetched
        } else {
            self.failedTransactionMonths.insert(month)
        }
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
