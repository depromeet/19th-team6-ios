import Foundation

import FoundationExtension

// MARK: - ServerDate

/// 우리 서버가 주고받는 날짜 문자열과 앱의 날짜 값 사이의 변환. 여러 DataProvider가 같은 형식을 같은 규칙으로 읽고 쓰게 하려고 한 곳에 둔다.
/// 서버 날짜에는 시간대가 없어서 기기 시간대의 그날로 본다. 화면도 기기 시간대로 날짜를 나누므로 서버가 준 날짜가 화면에 그대로 보인다.
///
/// ```swift
/// let date = try ServerDate.date(from: response.date)
/// ```
public enum ServerDate {

    /// 서버 날짜 문자열을 기기 시간대의 그날 0시로 바꾼다. 형식이 다르거나 `"2026-02-30"`처럼 없는 날짜면 에러를 던진다.
    /// 예: `"2026-12-18"` → 2026년 12월 18일 0시
    public static func date(from string: String) throws(ServerDateError) -> Date {
        // 없는 날짜는 파싱이 다음 달로 넘기므로, 다시 문자열로 바꿔 받은 값과 같은지 확인한다.
        guard let date = try? self.dayStyle.parse(string),
              self.dateString(from: date) == string else {
            throw .invalidDate(string)
        }

        return date
    }

    /// 날짜를 서버 날짜 문자열로 바꾼다. 기기 시간대로 본 그날이 된다. 내역 추가처럼 날짜를 서버로 보낼 때 쓴다.
    /// 예: 2026년 12월 18일 15시 → `"2026-12-18"`
    public static func dateString(from date: Date) -> String {
        date.formatted(self.dayStyle)
    }

    /// 연월을 서버의 연월 문자열로 바꾼다. 월별 API의 쿼리와 요청 바디에 쓴다.
    /// 예: 2026년 12월 → `"2026-12"`, 2027년 1월 → `"2027-01"`
    public static func string(from month: YearMonth) -> String {
        String(format: "%04d-%02d", month.year, month.month)
    }

    /// 서버의 `yyyy-MM-dd` 형식. 기기 달력이 불교력이나 일본력이어도 연도는 항상 서기로 읽고 쓴다.
    private static var dayStyle: Date.ISO8601FormatStyle {
        Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
    }
}

// MARK: - ServerDateError

/// `ServerDate`가 서버 날짜 문자열을 날짜로 바꾸다 던지는 실패.
public enum ServerDateError: Error {

    /// 형식이 다르거나 없는 날짜다. 받은 문자열을 담는다.
    case invalidDate(String)
}
