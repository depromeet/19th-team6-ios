import Foundation

/// 투표 등록 시점부터 허용하는 기간이다.
public enum VoteDuration: Int, CaseIterable, Sendable {

    case week = 168
    case threeDays = 72
    case oneDay = 24
    case halfDay = 12
    case sixHours = 6
}
