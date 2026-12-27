import Combine
import Foundation
import Observation

import BudgetDomain
import FeatureUtils
import FoundationExtension
import TransactionDomain

// MARK: - LedgerHomeViewModel

/// 홈 화면의 상태. 선택 날짜를 한 곳에서 들고, 캘린더·일일 내역·상단 연월이 모두 이 값을 따른다.
@MainActor
@Observable
public final class LedgerHomeViewModel {

    // MARK: 공통

    /// 선택한 날짜(0시). 처음엔 오늘이다.
    public private(set) var selectedDate: Date

    /// 오늘(0시). 미래 날짜를 가리는 기준이다. 날짜가 바뀌면 `updateToday(now:)`로 갱신한다.
    private(set) var today: Date

    /// 접힌 캘린더가 넘겨 볼 수 있는 주들의 일요일(0시). 최소 지원 연도 1월 1일이 있는 주부터 오늘이 있는 주까지.
    private(set) var pageableWeekStarts: [Date]

    // MARK: 일일 내역

    /// 달마다 내역을 어디까지 불러왔는지. 받은 내역은 그날 0시를 키로 묶고, 내역이 없는 날은 키가 없다. 아직 조회한 적 없는 달은 바깥 키가 없다.
    /// 받은 달을 들고 있어서 같은 달 안에서는 날짜를 바꾸자마자 그날 내역이 보인다. 내역은 구독으로 받아 넣는다.
    private var transactionStateByMonth: [YearMonth: LoadState<[Date: [Transaction]]>] = [:]

    /// 한 달의 내역을 구독하는 곳.
    @ObservationIgnored private let observeMonthlyTransactionsUseCase: any ObserveMonthlyTransactionsUseCase

    /// 한 달의 내역을 받아 오게 하는 곳. 결과는 구독으로 받는다.
    @ObservationIgnored private let loadMonthlyTransactionsUseCase: any LoadMonthlyTransactionsUseCase

    /// 달마다의 내역 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    // MARK: 목표

    /// 달마다 목표를 어디까지 불러왔는지. 목표를 정하지 않은 달은 `loaded(nil)`이고, 아직 조회한 적 없는 달은 키가 없다.
    private var budgetStateByMonth: [YearMonth: LoadState<MonthlyBudget?>] = [:]

    /// 한 달의 목표를 가져오는 곳.
    @ObservationIgnored private let fetchMonthlyBudgetUseCase: any FetchMonthlyBudgetUseCase

    /// 한 달의 목표를 저장하는 곳.
    @ObservationIgnored private let saveMonthlyBudgetUseCase: any SaveMonthlyBudgetUseCase

    /// 홈 상태를 만든다. `now`는 오늘을 정하는 기준이다.
    public init(
        observeMonthlyTransactionsUseCase: any ObserveMonthlyTransactionsUseCase,
        loadMonthlyTransactionsUseCase: any LoadMonthlyTransactionsUseCase,
        fetchMonthlyBudgetUseCase: any FetchMonthlyBudgetUseCase,
        saveMonthlyBudgetUseCase: any SaveMonthlyBudgetUseCase,
        now: Date = Date()
    ) {
        self.observeMonthlyTransactionsUseCase = observeMonthlyTransactionsUseCase
        self.loadMonthlyTransactionsUseCase = loadMonthlyTransactionsUseCase
        self.fetchMonthlyBudgetUseCase = fetchMonthlyBudgetUseCase
        self.saveMonthlyBudgetUseCase = saveMonthlyBudgetUseCase

        let today = Calendar.gregorian.startOfDay(for: now)
        self.today = today
        self.selectedDate = today
        self.pageableWeekStarts = Self.weekStarts(from: LedgerPolicy.firstSupportedDay, to: today)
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

    /// 선택 날짜가 있는 주와 그 앞뒤 주에 걸친 달들, 그리고 이번 달의 내역과 목표 중 아직 못 불러온 것만 동시에 불러온다. 이미 불러왔거나 불러오는 중인 달은 다시 조회하지 않는다.
    /// 앞뒤 주는 스와이프하는 동안 옆 주 금액이 비어 보이지 않게 미리 받는다. 펼친 달력의 달도 이 안에 든다. 이번 달은 요약 카드가 늘 쓴다.
    /// 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부르고, 날짜가 바뀌었을 때와 선택 날짜를 바꾼 뒤에도 부른다. 실패한 달은 여기서 다시 불러온다.
    func loadIfNeeded() async {
        let months = self.months(aroundWeekContaining: self.selectedDate).union([self.currentMonth])

        // 받는 중에 화면을 나가 뷰의 작업이 취소돼도 조회는 마저 끝나도록 따로 띄운다.
        await Task {
            await withTaskGroup(of: Void.self) { group in
                for month in months {
                    group.addTask { await self.fetchTransactionsIfNeeded(in: month) }
                    group.addTask { await self.fetchBudgetIfNeeded(in: month) }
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
        self.pageableWeekStarts = Self.weekStarts(from: LedgerPolicy.firstSupportedDay, to: today)
    }
}

// MARK: - 캘린더

extension LedgerHomeViewModel {

    /// 선택 날짜가 있는 달의 모든 주. 펼친 캘린더가 그린다. 한 주는 일요일부터 토요일까지 7칸이고, 그 달이 아닌 칸은 `nil`이다.
    var weeksOfDisplayedMonth: [[Date?]] {
        MonthGrid(year: self.displayedYear, month: self.displayedMonth).weeks
    }

    /// 선택 날짜가 있는 주의 일요일(0시).
    var selectedWeekStart: Date {
        MonthGrid.startOfWeek(containing: self.selectedDate)
    }

    /// `date`가 오늘 이후인지. 미래 날짜는 고를 수 없다.
    func isFuture(_ date: Date) -> Bool {
        date > self.today
    }

    /// `date`의 지출과 수입 합계(원). 내역이 없는 날은 둘 다 0이고, 그 달 내역을 불러오기 전이면 `nil`이다.
    func dailyTotal(on date: Date) -> (expense: Int, income: Int)? {
        self.transactions(on: date).map {
            (expense: $0.totalAmount(of: .expense), income: $0.totalAmount(of: .income))
        }
    }

    /// `date`에 하루 목표를 지켰는지. 내역이나 목표를 불러오기 전이거나 목표를 정하지 않은 달이면 `nil`이다.
    func isAchieved(on date: Date) -> Bool? {
        guard let budget = self.budgetStateByMonth[YearMonth(containing: date)]?.value ?? nil,
              let total = self.dailyTotal(on: date) else {
            return nil
        }

        return budget.isAchieved(dailyExpense: total.expense)
    }

    /// `weekStart`부터 시작하는 주의 같은 요일로 옮긴다. 미래로는 가지 않고 오늘에서, 과거로는 최소 지원 연도 1월 1일에서 멈춘다.
    func moveToWeek(startingOn weekStart: Date) async {
        let weekday = Calendar.gregorian.component(.weekday, from: self.selectedDate)
        let moved = MonthGrid.week(containing: weekStart)[weekday - 1]

        await self.selectDate(min(max(moved, LedgerPolicy.firstSupportedDay), self.today))
    }

    /// `date`를 선택 날짜로 바꾼다. 미래 날짜와 최소 지원 연도 이전 날짜는 고를 수 없다.
    public func selectDate(_ date: Date) async {
        guard !self.isFuture(date),
              date >= LedgerPolicy.firstSupportedDay,
              !Calendar.gregorian.isDate(date, inSameDayAs: self.selectedDate) else {
            return
        }

        self.selectedDate = date
        await self.loadIfNeeded()
    }

    /// `date`가 있는 달로 옮긴다. 이번 달이면 오늘, 지난 달이면 그 달 1일을 고른다. 미래 달과 최소 지원 연도 이전은 무시한다.
    func selectMonth(containing date: Date) async {
        if Calendar.gregorian.isDate(date, equalTo: self.today, toGranularity: .month) {
            await self.selectDate(self.today)
        } else if let firstDay = YearMonth(containing: date).firstDay {
            await self.selectDate(firstDay)
        }
    }

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들. 보통 하나, 달이 바뀌는 곳에서는 둘이다. 미래 날짜는 금액을 보이지 않아 빼고 센다.
    private func months(aroundWeekContaining date: Date) -> Set<YearMonth> {
        let days = (-1 ... 1).flatMap { offset in
            Calendar.gregorian.date(byAdding: .day, value: offset * 7, to: date)
                .map { MonthGrid.week(containing: $0) } ?? []
        }

        return Set(days.filter { !self.isFuture($0) }.map { YearMonth(containing: $0) })
    }
}

// MARK: - 일일 내역

extension LedgerHomeViewModel {

    /// 선택 날짜의 지출과 수입 내역을 어디까지 불러왔는지. 이미 불러온 달이면 늘 `loaded`이고, 내역이 없는 날이면 둘 다 빈 배열이다.
    var transactionsLoadState: LoadState<(expenses: [Transaction], incomes: [Transaction])> {
        switch self.transactionStateByMonth[YearMonth(containing: self.selectedDate)] {
        case .loaded:
            let transactions = self.transactions(on: self.selectedDate) ?? []
            return .loaded((
                expenses: transactions.filter { $0.category.type == .expense },
                incomes: transactions.filter { $0.category.type == .income }
            ))
        case .failed:
            return .failed
        case .loading, nil:
            return .loading
        }
    }

    /// `date`의 내역. 내역이 없는 날은 빈 배열이고, 그 달을 불러오기 전이면 `nil`이다.
    private func transactions(on date: Date) -> [Transaction]? {
        self.transactionStateByMonth[YearMonth(containing: date)]?.value
            .map { $0[Calendar.gregorian.startOfDay(for: date)] ?? [] }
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

        self.transactionStateByMonth[month, default: .loading].startLoading()

        do {
            try await self.loadMonthlyTransactionsUseCase.execute(year: month.year, month: month.month)
        } catch {
            self.transactionStateByMonth[month]?.fail()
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
    private func updateTransactions(_ transactions: [Transaction], in month: YearMonth) {
        let transactionsByDay = Dictionary(grouping: transactions) { Calendar.gregorian.startOfDay(for: $0.date) }
        self.transactionStateByMonth[month, default: .loading].receive(transactionsByDay)
    }
}

// MARK: - 목표

extension LedgerHomeViewModel {

    /// 오늘이 속한 달. 요약 카드와 목표 설정이 이 달을 다룬다.
    var currentMonth: YearMonth { YearMonth(containing: self.today) }

    /// 이번 달 목표 금액(원). 불러오기 전이거나 정하지 않았으면 `nil`이다.
    var currentBudgetAmount: Int? {
        (self.budgetStateByMonth[self.currentMonth]?.value ?? nil)?.amount
    }

    /// 요약 카드에 보일 값을 어디까지 불러왔는지. 선택 날짜와 상관없이 오늘과 이번 달 기준이다.
    func budgetSummaryLoadState(for period: BudgetSummary.Period) -> LoadState<BudgetSummary> {
        let transactionState = self.transactionStateByMonth[self.currentMonth] ?? .loading
        let budgetState = self.budgetStateByMonth[self.currentMonth] ?? .loading

        switch (transactionState, budgetState) {
        case (.failed, _), (_, .failed):
            return .failed
        case (.loading, _), (_, .loading):
            return .loading
        case let (.loaded(transactionsByDay), .loaded(budget)):
            switch period {
            case .today:
                return .loaded(BudgetSummary(
                    period: period,
                    spent: transactionsByDay[self.today, default: []].totalAmount(of: .expense),
                    goal: budget?.dailyGoal
                ))
            case .month:
                return .loaded(BudgetSummary(
                    period: period,
                    spent: transactionsByDay.values.joined().totalAmount(of: .expense),
                    goal: budget?.amount
                ))
            }
        }
    }

    /// 목표를 저장한다. 성공하면 요약 카드와 캘린더에 바로 반영되고, 실패하면 이전 목표를 두고 에러를 던진다.
    func saveBudget(_ budget: MonthlyBudget) async throws {
        try await self.saveMonthlyBudgetUseCase.execute(budget)

        let month = YearMonth(year: budget.year, month: budget.month)
        self.budgetStateByMonth[month, default: .loading].receive(budget)
    }

    /// `month`의 목표를 아직 못 불러왔고 불러오는 중도 아니면 불러온다.
    private func fetchBudgetIfNeeded(in month: YearMonth) async {
        switch self.budgetStateByMonth[month] {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.budgetStateByMonth[month, default: .loading].startLoading()

        do {
            let budget = try await self.fetchMonthlyBudgetUseCase.execute(year: month.year, month: month.month)
            self.budgetStateByMonth[month]?.receive(budget)
        } catch {
            self.budgetStateByMonth[month]?.fail()
        }
    }
}
