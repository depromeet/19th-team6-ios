import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - FetchMonthlyAchievementUseCase

/// 한 달의 날짜별 합계에 그 달 목표로 달성 여부를 붙인다.
public protocol FetchMonthlyAchievementUseCase: Sendable {

    /// `year`년 `month`월의 달성 결과를 가져온다.
    func execute(year: Int, month: Int) async throws -> MonthlyAchievement
}

// MARK: - FetchMonthlyAchievementUseCaseImpl

/// 날짜별 합계는 TransactionDomain에서, 목표는 Repository에서 받아 합치는 구현.
public struct FetchMonthlyAchievementUseCaseImpl {

    /// 그 달의 날짜별 합계를 만드는 곳.
    private let fetchMonthlyDailySummaries: any FetchMonthlyDailySummariesUseCase

    /// 그 달의 목표를 가져오는 곳.
    private let budgetRepository: any BudgetRepository

    /// 하루 목표를 구할 때 그 달 일수를 세는 기준.
    private let calendar: Calendar

    /// 구현을 만든다.
    public init(
        fetchMonthlyDailySummaries: any FetchMonthlyDailySummariesUseCase,
        budgetRepository: any BudgetRepository,
        calendar: Calendar = .gregorian
    ) {
        self.fetchMonthlyDailySummaries = fetchMonthlyDailySummaries
        self.budgetRepository = budgetRepository
        self.calendar = calendar
    }
}

// MARK: - FetchMonthlyAchievementUseCase

extension FetchMonthlyAchievementUseCaseImpl: FetchMonthlyAchievementUseCase {

    public func execute(year: Int, month: Int) async throws -> MonthlyAchievement {
        // 합계와 목표를 동시에 요청하고, 모두 올 때까지 기다린다.
        async let summaries = self.fetchMonthlyDailySummaries.execute(year: year, month: month)
        async let budget = self.budgetRepository.fetchBudget(year: year, month: month)

        let (fetchedSummaries, fetchedBudget) = try await (summaries, budget)

        let days = fetchedSummaries.map { summary in
            DailyAchievement(
                summary: summary,
                isAchieved: fetchedBudget
                    .flatMap { $0.isAchieved(dailyExpense: summary.expense, calendar: self.calendar) }
            )
        }

        return MonthlyAchievement(budget: fetchedBudget, days: days)
    }
}
