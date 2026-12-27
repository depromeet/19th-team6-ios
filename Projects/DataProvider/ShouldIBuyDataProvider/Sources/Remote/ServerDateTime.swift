import Foundation

// MARK: - ServerDateTime

/// 서버가 주는 시각 문자열을 앱의 시각으로 바꾸는 변환. 마감 시각과 댓글 작성 시각에 쓴다.
/// 서버 시각에는 시간대가 없고 항상 한국 시간이라, 기기 시간대와 상관없이 한국 시간으로 읽는다.
enum ServerDateTime {

    // TODO: 서버가 시각에 시간대(`+09:00`)를 붙여 주면 이 타입을 지운다. DTO에서 `Date`로 바로 받고, `APIClient`의 디코더에 `.iso8601`을 설정한다.

    /// 서버 시각 문자열을 시각으로 바꾼다. 형식이 다르면 오류를 던진다.
    /// 예: `"2026-12-20T04:48:05"` → 한국 시간 12월 20일 4시 48분 5초
    static func date(from string: String) throws -> Date {
        try self.style.parse(string)
    }

    /// 서버의 `yyyy-MM-dd'T'HH:mm:ss` 형식. 서버는 한국 시간을 시간대 표시 없이 주므로, 한국 시간(UTC+9)으로 읽는다.
    private static var style: Date.ISO8601FormatStyle {
        Date.ISO8601FormatStyle(timeZone: TimeZone(secondsFromGMT: 9 * 60 * 60) ?? .gmt)
            .year().month().day()
            .time(includingFractionalSeconds: false)
    }
}
