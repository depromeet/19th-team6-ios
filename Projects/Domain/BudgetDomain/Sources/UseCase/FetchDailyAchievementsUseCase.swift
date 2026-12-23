import Foundation

import FoundationExtension

// MARK: - FetchDailyAchievementsUseCase

/// 한 달 하루하루의 합계와 달성 결과를 가져온다. 캘린더 칸을 그리는 데 쓴다.
public protocol FetchDailyAchievementsUseCase: Sendable {

    /// `year`년 `month`월의 1일부터 말일까지 달성 결과를 가져온다. 기록이 없는 날도 합계 0으로 들어 있다.
    func execute(year: Int, month: Int) async throws -> [DailyAchievement]
}

// MARK: - FetchDailyAchievementsUseCaseImpl

/// Repository가 준 기록 있는 날의 결과에, 기록이 없는 날을 채워 한 달을 완성하는 구현.
public struct FetchDailyAchievementsUseCaseImpl {

    /// 그 달의 목표와 기록 있는 날의 결과를 가져오는 곳.
    private let budgetRepository: any BudgetRepository

    /// 구현을 만든다.
    public init(budgetRepository: any BudgetRepository) {
        self.budgetRepository = budgetRepository
    }
}

// MARK: - FetchDailyAchievementsUseCase

extension FetchDailyAchievementsUseCaseImpl: FetchDailyAchievementsUseCase {

    public func execute(year: Int, month: Int) async throws -> [DailyAchievement] {
        guard let interval = Calendar.gregorian.dateInterval(year: year, month: month),
              let numberOfDays = Calendar.gregorian.numberOfDays(year: year, month: month)
        else {
            assertionFailure("잘못된 연월입니다: \(year)년 \(month)월")
            return []
        }

        let achievement = try await self.budgetRepository.fetchMonthlyAchievement(year: year, month: month)

        let recordedByDay = Dictionary(achievement.recordedDays.map { ($0.date, $0) }) { first, _ in first }

        // 기록이 없는 날은 지출 0원으로 보고 달성을 판정한다.
        let isEmptyDayAchieved = achievement.budget.flatMap { $0.isAchieved(dailyExpense: 0) }

        return (0 ..< numberOfDays).compactMap { offset -> DailyAchievement? in
            guard let date = Calendar.gregorian.date(byAdding: .day, value: offset, to: interval.start) else {
                return nil
            }

            return recordedByDay[date] ?? DailyAchievement(
                date: date,
                expense: 0,
                income: 0,
                isAchieved: isEmptyDayAchieved
            )
        }
    }
}
