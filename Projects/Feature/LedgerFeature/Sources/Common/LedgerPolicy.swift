import Foundation

// MARK: - LedgerPolicy

/// 가계부 화면들이 같이 따르는 기획 규칙.
enum LedgerPolicy {

    /// 가계부에서 볼 수 있는 가장 이른 연도. 캘린더 주 이동과 월 선택이 이 해 1월보다 앞으로 가지 않는다.
    static let minimumSupportedYear = 2024

    /// 내역 내용의 최대 글자 수.
    static let maximumContentLength = 20

    /// 내역 금액의 최댓값(원).
    static let maximumAmount = 99_999_999

    /// 고를 수 있는 가장 이른 날(최소 지원 연도 1월 1일 0시). 날짜를 만들 수 없으면 `nil`이다.
    static func firstSupportedDay(calendar: Calendar) -> Date? {
        calendar.date(from: DateComponents(year: self.minimumSupportedYear, month: 1, day: 1))
    }
}
