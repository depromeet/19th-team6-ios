import Foundation

// MARK: - ShouldIBuyDeadlineOption

/// 작성 화면의 마감 선택지입니다.
enum ShouldIBuyDeadlineOption: Int {

    /// 일주일 뒤 마감합니다.
    case week = 168

    /// 3일 뒤 마감합니다.
    case threeDays = 72

    /// 24시간 뒤 마감합니다.
    case day = 24

    /// 12시간 뒤 마감합니다.
    case twelveHours = 12

    /// 6시간 뒤 마감합니다.
    case sixHours = 6

    /// 3시간 뒤 마감합니다.
    case threeHours = 3

    /// 도메인 등록 요청에 넘길 기간을 초 단위로 반환합니다.
    var seconds: TimeInterval { TimeInterval(self.rawValue) * 3600 }

    /// 작성 화면에 표시하는 마감 기간입니다.
    var label: String {
        switch self {
        case .week:
            "일주일"
        case .threeDays:
            "\(3.formatted())일"
        case .day, .twelveHours, .sixHours, .threeHours:
            "\(self.rawValue.formatted())시간"
        }
    }
}

// MARK: - CaseIterable

extension ShouldIBuyDeadlineOption: CaseIterable {}
