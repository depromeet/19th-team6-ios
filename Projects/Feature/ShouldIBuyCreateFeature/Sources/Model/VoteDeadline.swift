import ShouldIBuyDomain

extension VoteDuration {

    /// 하루까지는 시간 단위로 보여 준다.
    var title: String {
        switch self {
        case .week: "일주일"
        case .threeDays: "3일"
        default: "\(self.rawValue)시간"
        }
    }
}
