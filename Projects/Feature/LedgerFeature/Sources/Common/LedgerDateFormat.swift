import Foundation

import FoundationExtension

// MARK: - LedgerDateFormat

/// 가계부 화면에 보이는 날짜 글자를 만든다.
enum LedgerDateFormat {

    /// 월, 일, 요일. 예: 2026년 11월 20일 → "11월 20일 (금)".
    static func day(_ date: Date) -> String {
        let style = Date.FormatStyle(locale: Locale(identifier: "ko_KR"), calendar: .gregorian)
        return date.formatted(style.month().day().weekday())
    }
}
