import TransactionDomain

// MARK: - DailyAchievement

/// 하루 요약과 그날 목표를 지켰는지.
public struct DailyAchievement: Sendable {

    /// 그날의 지출·수입 요약.
    public let summary: DailySummary

    /// 하루 목표를 지켰는지. 그 달 목표가 없으면 `nil`. 오늘·미래 날짜를 어떻게 보여 줄지는 화면이 정한다.
    public let isAchieved: Bool?

    /// 하루 달성 결과를 만든다.
    public init(summary: DailySummary, isAchieved: Bool?) {
        self.summary = summary
        self.isAchieved = isAchieved
    }
}
