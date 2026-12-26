import Combine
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
    @ObservationIgnored private let fetchDailyAchievementsUseCase: any FetchDailyAchievementsUseCase

    /// 지금 달성 결과를 불러오는 중인 달. 응답이 오기 전에 같은 달을 또 조회하지 않게 한다.
    @ObservationIgnored private var loadingAchievementMonths: Set<YearMonth> = []

    // MARK: 일일 내역

    /// 달마다 내역을 어디까지 불러왔는지. 아직 조회한 적 없는 달은 키가 없다.
    /// 받은 달을 들고 있어서 같은 달 안에서는 날짜를 바꾸자마자 그날 내역이 보인다. 내역은 구독으로 받아 넣는다.
    private var transactionStateByMonth: [YearMonth: MonthlyTransactionsState] = [:]

    /// 한 달의 내역을 구독하는 곳.
    @ObservationIgnored private let observeMonthlyTransactionsUseCase: any ObserveMonthlyTransactionsUseCase

    /// 한 달의 내역을 받아 오게 하는 곳. 결과는 구독으로 받는다.
    @ObservationIgnored private let loadMonthlyTransactionsUseCase: any LoadMonthlyTransactionsUseCase

    /// 달마다의 내역 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 홈 상태를 만든다. `now`는 오늘을 정하는 기준이다.
    public init(
        fetchDailyAchievementsUseCase: any FetchDailyAchievementsUseCase,
        observeMonthlyTransactionsUseCase: any ObserveMonthlyTransactionsUseCase,
        loadMonthlyTransactionsUseCase: any LoadMonthlyTransactionsUseCase,
        now: Date = Date()
    ) {
        self.fetchDailyAchievementsUseCase = fetchDailyAchievementsUseCase
        self.observeMonthlyTransactionsUseCase = observeMonthlyTransactionsUseCase
        self.loadMonthlyTransactionsUseCase = loadMonthlyTransactionsUseCase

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

    /// 선택 날짜가 있는 주와 그 앞뒤 주에 걸친 달들의 달성 결과와 내역 중 아직 못 불러온 달만 동시에 불러온다. 이미 불러왔거나 불러오는 중인 달은 다시 조회하지 않는다.
    /// 앞뒤 주는 스와이프하는 동안 옆 주 금액이 비어 보이지 않게 미리 받는다. 펼친 달력의 달도 이 안에 든다.
    /// 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부르고, 선택 날짜를 바꾼 뒤에도 부른다. 실패한 달은 여기서 다시 불러온다.
    func loadIfNeeded() async {
        let months = self.months(aroundWeekContaining: self.selectedDate)

        // 받는 중에 화면을 나가 뷰의 작업이 취소돼도 조회는 마저 끝나도록 따로 띄운다.
        await Task {
            await withTaskGroup(of: Void.self) { group in
                group.addTask { await self.fetchAchievementsIfNeeded(in: months) }

                for month in months {
                    group.addTask { await self.fetchTransactionsIfNeeded(in: month) }
                }
            }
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

    /// `months` 중 아직 못 불러온 달의 달성 결과를 불러온다.
    private func fetchAchievementsIfNeeded(in months: Set<YearMonth>) async {
        await self.fetchAchievements(in: months.filter {
            !self.hasAchievements(in: $0) && !self.loadingAchievementMonths.contains($0)
        })
    }

    /// `months`의 달성 결과를 동시에 불러와 날짜별로 넣는다. 실패한 달은 넣지 않아, 다시 받는 중이었으면 이전 합계가 남는다.
    /// 추후 오류 디자인 나오면 추가 필요.
    private func fetchAchievements(in months: Set<YearMonth>) async {
        self.loadingAchievementMonths.formUnion(months)

        let fetchDailyAchievementsUseCase = self.fetchDailyAchievementsUseCase

        await withTaskGroup(of: (month: YearMonth, days: [DailyAchievement]?).self) { group in
            for month in months {
                group.addTask {
                    let days = try? await fetchDailyAchievementsUseCase.execute(year: month.year, month: month.month)
                    return (month, days)
                }
            }

            // 한 달이 늦어도 먼저 온 달은 바로 보이도록 도착하는 대로 넣는다.
            for await result in group {
                self.loadingAchievementMonths.remove(result.month)

                for day in result.days ?? [] {
                    self.achievementByDate[Calendar.gregorian.startOfDay(for: day.date)] = day
                }
            }
        }
    }

    /// 그 달의 달성 결과를 불러왔는지. 한 달은 1일부터 말일까지 한 번에 들어오므로 1일만 본다.
    private func hasAchievements(in month: YearMonth) -> Bool {
        month.firstDay.flatMap { self.dailyAchievement(on: $0) } != nil
    }

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들. 보통 하나, 달이 바뀌는 곳에서는 둘이다.
    private func months(aroundWeekContaining date: Date) -> Set<YearMonth> {
        let days = (-1 ... 1).flatMap { offset in
            Calendar.gregorian.date(byAdding: .day, value: offset * 7, to: date)
                .map { MonthGrid.week(containing: $0) } ?? []
        }

        return Set(days.map { YearMonth(containing: $0) })
    }
}

// MARK: - 일일 내역

extension LedgerHomeViewModel {

    /// 선택 날짜의 내역 카드가 무엇을 보여 줄지. 이미 불러온 달이면 늘 `loaded`다.
    var transactionsLoadState: TransactionsLoadState {
        switch self.transactionStateByMonth[YearMonth(containing: self.selectedDate)] {
        case let .loaded(monthlyTransactions):
            let transactions = monthlyTransactions
                .filter { Calendar.gregorian.isDate($0.date, inSameDayAs: self.selectedDate) }
            return .loaded(
                expenses: transactions.filter { $0.category.type == .expense },
                incomes: transactions.filter { $0.category.type == .income }
            )
        case .failed:
            return .failed
        case .loading, nil:
            return .loading
        }
    }

    /// `month`의 내역을 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 처음 불러오는 달은 구독도 시작한다.
    private func fetchTransactionsIfNeeded(in month: YearMonth) async {
        switch self.transactionStateByMonth[month] {
        case .loading, .loaded:
            return
        case .failed:
            break
        case nil:
            self.observeTransactions(in: month)
        }

        self.transactionStateByMonth[month] = .loading

        do {
            try await self.loadMonthlyTransactionsUseCase.execute(year: month.year, month: month.month)
        } catch {
            self.transactionStateByMonth[month] = .failed
        }
    }

    /// `month`의 내역을 구독한다. 내역이 올 때마다 `updateTransactions(_:in:)`를 부른다.
    private func observeTransactions(in month: YearMonth) {
        self.observeMonthlyTransactionsUseCase.execute(year: month.year, month: month.month)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] transactions in self?.updateTransactions(transactions, in: month) }
            .store(in: &self.cancellables)
    }

    /// 구독으로 받은 `month`의 내역을 화면 상태에 넣는다. 그 달을 받아 왔을 때와, 다른 화면에서 그 달 내역을 바꿨을 때 불린다.
    /// 내역이 바뀌면 서버가 계산하는 그 달의 달성 결과도 다시 받는다.
    private func updateTransactions(_ transactions: [Transaction], in month: YearMonth) {
        // 이미 받은 달이 또 오면 내역이 바뀐 것이다.
        if case .loaded = self.transactionStateByMonth[month] {
            Task { await self.fetchAchievements(in: [month]) }
        }

        self.transactionStateByMonth[month] = .loaded(transactions)
    }
}

// MARK: - MonthlyTransactionsState

/// 한 달의 내역을 어디까지 불러왔는지. 화면에 그날 내역만 골라 주는 `TransactionsLoadState`와 달리 한 달 전체를 담는다.
private enum MonthlyTransactionsState {

    /// 불러오는 중이다. 응답이 오기 전에 같은 달을 또 조회하지 않는다.
    case loading

    /// 불러온 그 달의 내역 전체. 내역이 없는 달이면 빈 배열이다.
    case loaded([Transaction])

    /// 마지막 조회가 실패했다. 다음에 그 달이 필요할 때 다시 불러온다.
    case failed
}

// MARK: - TransactionsLoadState

/// 선택 날짜의 내역을 어디까지 불러왔는지. 내역은 불러왔을 때만 들어 있다.
enum TransactionsLoadState {

    /// 그 달을 아직 불러오지 못했다. 처음 불러오는 중이다.
    case loading

    /// 그 달을 불러왔다. 그날의 지출과 수입 내역이고, 내역이 없는 날이면 둘 다 빈 배열이다.
    case loaded(expenses: [Transaction], incomes: [Transaction])

    /// 그 달을 한 번도 불러오지 못했고 마지막 조회가 실패했다.
    case failed
}
