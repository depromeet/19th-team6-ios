import Foundation
import Observation

import BudgetDomain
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

    /// 날짜 계산 기준.
    let calendar: Calendar

    /// 고를 수 있는 가장 이른 날(최소 지원 연도 1월 1일 0시). 이보다 앞 날짜는 고를 수 없다.
    private let firstSupportedDay: Date

    /// 접힌 캘린더가 넘겨 볼 수 있는 주들의 일요일(0시). 최소 지원 연도 1월 1일이 있는 주부터 오늘이 있는 주까지.
    private(set) var pageableWeekStarts: [Date]

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    // MARK: 캘린더

    /// 캘린더를 한 달 전체로 펼쳤는지. 접혀 있으면 선택 날짜가 있는 주만 보인다.
    private(set) var isExpanded = false

    /// 지금까지 불러온 날짜별 요약과 달성 여부. 키는 그날 0시다. 아직 못 불러온 날은 없다.
    private(set) var achievementByDate: [Date: DailyAchievement] = [:]

    /// 한 달의 달성 결과를 가져오는 곳.
    @ObservationIgnored private let fetchMonthlyAchievement: any FetchMonthlyAchievementUseCase

    /// 달성 결과 조회마다 새로 매기는 번호. 조회가 겹쳤을 때 어느 응답이 최신인지 가리려고 둔다.
    /// 먼저 시작한 조회가 늦게 끝나면 이전 값으로 덮어쓰기 때문이다(스와이프를 빠르게 하거나 `refresh()`가 겹칠 때).
    @ObservationIgnored private var achievementsRequestID = 0

    /// 달마다 그 달을 마지막으로 조회한 요청 번호. 조회 한 번이 여러 달을 가져오므로,
    /// 응답이 오면 달마다 이 번호와 비교해 그 달을 더 나중에 조회한 요청이 있는 달만 버린다.
    @ObservationIgnored private var latestAchievementsRequestIDByMonth: [DateComponents: Int] = [:]

    // MARK: 일일 내역

    /// 선택 날짜의 내역.
    private(set) var transactions: [CategorizedTransaction] = []

    /// 내역 조회 실패를 알리고 있는지. 뷰가 알림을 닫으면 `false`로 돌려놓는다.
    var isShowingTransactionsLoadFailure = false

    /// 마지막으로 시작한 내역 조회의 번호. 늦게 끝난 이전 조회의 응답을 버리는 데 쓴다.
    @ObservationIgnored private var transactionsRequestID = 0

    /// 하루의 내역을 가져오는 곳.
    @ObservationIgnored private let fetchDailyTransactions: any FetchDailyTransactionsUseCase

    // MARK: 화면 이동

    /// 홈 위에 띄운 화면. 띄운 화면이 없으면 `nil`이다.
    private(set) var destination: Destination?

    /// 기록할 날짜를 받아 내역추가 화면 상태를 만든다. 만드는 법은 조립하는 쪽(App, 데모)이 정한다.
    @ObservationIgnored private let makeAddTransactionViewModel: @MainActor (Date) -> AddTransactionViewModel

    /// 홈 상태를 만든다. `now`는 오늘을 정하는 기준이다.
    public init(
        fetchMonthlyAchievement: any FetchMonthlyAchievementUseCase,
        fetchDailyTransactions: any FetchDailyTransactionsUseCase,
        makeAddTransactionViewModel: @escaping @MainActor (Date) -> AddTransactionViewModel,
        calendar: Calendar = .current,
        now: Date = Date()
    ) {
        self.fetchMonthlyAchievement = fetchMonthlyAchievement
        self.fetchDailyTransactions = fetchDailyTransactions
        self.makeAddTransactionViewModel = makeAddTransactionViewModel
        self.calendar = calendar

        let today = calendar.startOfDay(for: now)
        let firstSupportedDay = LedgerPolicy.firstSupportedDay(calendar: calendar) ?? today
        self.today = today
        self.selectedDate = today
        self.firstSupportedDay = firstSupportedDay
        self.pageableWeekStarts = Self.weekStarts(from: firstSupportedDay, to: today, calendar: calendar)
    }

    /// `start`가 있는 주부터 `end`가 있는 주까지 각 주의 일요일(0시).
    private static func weekStarts(from start: Date, to end: Date, calendar: Calendar) -> [Date] {
        let firstWeekStart = MonthGrid.startOfWeek(containing: start, calendar: calendar)
        let lastWeekStart = MonthGrid.startOfWeek(containing: end, calendar: calendar)
        return Array(
            sequence(first: firstWeekStart) { calendar.date(byAdding: .day, value: 7, to: $0) }
                .prefix { $0 <= lastWeekStart }
        )
    }
}

// MARK: - 공통

extension LedgerHomeViewModel {

    /// 선택 날짜가 속한 연도.
    var displayedYear: Int { self.calendar.component(.year, from: self.selectedDate) }

    /// 선택 날짜가 속한 달.
    var displayedMonth: Int { self.calendar.component(.month, from: self.selectedDate) }

    /// 아직 안 불러왔으면 불러온다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        guard !self.hasLoaded else {
            return
        }

        self.hasLoaded = true
        await self.reloadForSelectedDate()
    }

    /// 날짜가 바뀌었을 때 뷰가 부른다. 오늘과 넘겨 볼 수 있는 주를 `now` 기준으로 다시 정한다. 선택 날짜는 그대로 둔다.
    func updateToday(now: Date = Date()) {
        let today = self.calendar.startOfDay(for: now)
        guard today != self.today else {
            return
        }

        self.today = today
        self.pageableWeekStarts = Self.weekStarts(from: self.firstSupportedDay, to: today, calendar: self.calendar)
    }

    /// 내역을 추가·수정·삭제한 화면이 저장 콜백에서 부른다. 지금 보이는 달과 내역을 다시 불러온다.
    public func refresh() async {
        await self.reloadForSelectedDate()
    }

    /// 선택 날짜 기준으로 캘린더의 달성 결과와 일일 내역을 동시에 다시 불러온다.
    private func reloadForSelectedDate() async {
        let date = self.selectedDate

        async let achievements: Void = self.fetchAchievements(aroundWeekContaining: date)
        async let transactions: Void = self.fetchTransactions(on: date)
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
            return [MonthGrid.week(containing: self.selectedDate, calendar: self.calendar)]
        }

        return MonthGrid(year: self.displayedYear, month: self.displayedMonth, calendar: self.calendar).weeks
    }

    /// 오늘이 속한 연도.
    var currentYear: Int { self.calendar.component(.year, from: self.today) }

    /// 오늘이 속한 달.
    var currentMonth: Int { self.calendar.component(.month, from: self.today) }

    /// 선택 날짜가 있는 주의 일요일(0시).
    var selectedWeekStart: Date {
        MonthGrid.startOfWeek(containing: self.selectedDate, calendar: self.calendar)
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
        self.selectedWeekStart < MonthGrid.startOfWeek(containing: self.today, calendar: self.calendar)
    }

    /// `date`가 오늘 이후인지. 미래 날짜는 고를 수 없다.
    func isFuture(_ date: Date) -> Bool {
        date > self.today
    }

    /// `date`의 하루 요약과 달성 여부. 불러오기 전이면 `nil`.
    func dailyAchievement(on date: Date) -> DailyAchievement? {
        self.achievementByDate[self.calendar.startOfDay(for: date)]
    }

    /// `weekStart`부터 시작하는 주의 같은 요일로 옮긴다. 미래로는 가지 않고 오늘에서, 과거로는 최소 지원 연도 1월 1일에서 멈춘다.
    func moveToWeek(startingOn weekStart: Date) async {
        let currentWeekStart = self.selectedWeekStart
        guard weekStart != currentWeekStart else {
            return
        }

        let weekdayOffset = self.calendar.dateComponents([.day], from: currentWeekStart, to: self.selectedDate).day ?? 0
        guard let moved = self.calendar.date(byAdding: .day, value: weekdayOffset, to: weekStart) else {
            return
        }

        self.selectedDate = min(max(moved, self.firstSupportedDay), self.today)
        await self.reloadForSelectedDate()
    }

    /// `date`를 선택 날짜로 바꾼다. 미래 날짜와 최소 지원 연도 이전 날짜는 고를 수 없다.
    func selectDate(_ date: Date) async {
        guard !self.isFuture(date),
              date >= self.firstSupportedDay,
              !self.calendar.isDate(date, inSameDayAs: self.selectedDate) else {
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
        } else if let firstDay = self.calendar.date(from: DateComponents(year: year, month: month, day: 1)) {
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
        let fetchMonthlyAchievement = self.fetchMonthlyAchievement

        self.achievementsRequestID += 1
        let requestID = self.achievementsRequestID
        for month in months {
            self.latestAchievementsRequestIDByMonth[DateComponents(year: month.year, month: month.month)] = requestID
        }

        let results = await withTaskGroup(of: (year: Int, month: Int, days: [DailyAchievement]?).self) { group in
            for month in months {
                group.addTask {
                    let result = try? await fetchMonthlyAchievement.execute(year: month.year, month: month.month)
                    return (month.year, month.month, result?.days)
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
                self.achievementByDate[self.calendar.startOfDay(for: day.summary.date)] = day
            }
        }
    }

    /// `date`가 있는 주와 그 앞뒤 주에 걸친 달들. 보통 하나, 달이 바뀌는 곳에서는 둘이다.
    private func months(aroundWeekContaining date: Date) -> [(year: Int, month: Int)] {
        var result: [(year: Int, month: Int)] = []
        let days = (-1 ... 1).flatMap { offset in
            self.calendar.date(byAdding: .day, value: offset * 7, to: date)
                .map { MonthGrid.week(containing: $0, calendar: self.calendar) } ?? []
        }

        for day in days {
            let components = self.calendar.dateComponents([.year, .month], from: day)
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

    /// 선택 날짜의 지출 내역.
    var expenses: [CategorizedTransaction] {
        self.transactions.filter { $0.type == .expense }
    }

    /// 선택 날짜의 수입 내역.
    var incomes: [CategorizedTransaction] {
        self.transactions.filter { $0.type == .income }
    }

    /// 선택 날짜의 지출 합계(원). 목록과 같은 내역에서 더한다. 불러오기 전이면 0.
    var dailyExpense: Int {
        self.expenses.reduce(0) { $0 + $1.transaction.amount }
    }

    /// `date`의 내역을 불러온다. 응답이 왔을 때 더 나중에 시작한 조회가 있으면 버린다.
    /// 선택 날짜가 바뀌면 늘 새로 조회하므로, 다른 날짜의 응답과 같은 날짜의 이전 응답이 함께 걸러진다.
    /// 실패하면 이전 값을 그대로 두고 실패를 알린다.
    private func fetchTransactions(on date: Date) async {
        self.transactionsRequestID += 1
        let requestID = self.transactionsRequestID

        let fetched = try? await self.fetchDailyTransactions.execute(date: date)
        guard requestID == self.transactionsRequestID else {
            return
        }

        guard let fetched else {
            self.isShowingTransactionsLoadFailure = true
            return
        }

        self.transactions = fetched
    }
}

// MARK: - 화면 이동

extension LedgerHomeViewModel {

    /// 홈 위에 띄우는 화면. 화면 상태를 들고 있고, 같은 상태 객체인지로 같은 화면인지 가린다.
    public enum Destination: Hashable {

        /// 내역추가 화면.
        case addTransaction(AddTransactionViewModel)

        public static func == (lhs: Destination, rhs: Destination) -> Bool {
            switch (lhs, rhs) {
            case let (.addTransaction(lhs), .addTransaction(rhs)):
                lhs === rhs
            }
        }

        public func hash(into hasher: inout Hasher) {
            switch self {
            case let .addTransaction(viewModel):
                hasher.combine(ObjectIdentifier(viewModel))
            }
        }
    }

    /// 선택 날짜로 기록하는 내역추가 화면을 띄운다.
    func startAddingTransaction() {
        self.show(.addTransaction(self.makeAddTransactionViewModel(self.selectedDate)))
    }

    /// 띄운 화면을 내린다. 화면이 닫힐 때 뷰가 부른다.
    func closeDestination() {
        self.destination = nil
    }

    /// `destination`을 띄우고, 그 화면이 끝났을 때 홈이 할 일을 연결한다.
    private func show(_ destination: Destination) {
        switch destination {
        case let .addTransaction(viewModel):
            viewModel.onRecord = { [weak self] date in
                Task { await self?.showRecordedDate(date) }
            }
        }

        self.destination = destination
    }

    /// 기록한 날짜를 선택하고 다시 불러온다. 이미 선택한 날짜여도 새 내역이 보이도록 다시 불러온다.
    private func showRecordedDate(_ date: Date) async {
        self.selectedDate = self.calendar.startOfDay(for: date)
        await self.reloadForSelectedDate()
    }
}
