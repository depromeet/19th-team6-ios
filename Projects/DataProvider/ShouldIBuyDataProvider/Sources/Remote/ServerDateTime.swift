import Foundation

// MARK: - ServerDateTime

/// 서버가 주는 시각 문자열을 앱의 시각으로 바꾸는 변환. 마감 시각과 댓글 작성 시각에 쓴다.
/// 서버 시각에는 시간대가 없고 항상 한국 시간이라, 기기 시간대와 상관없이 한국 시간으로 읽는다.
enum ServerDateTime {

    /// 서버 시각 문자열을 시각으로 바꾼다. 형식이 다르면 오류를 던진다.
    /// 예: `"2026-12-20T04:48:05"` → 한국 시간 12월 20일 4시 48분 5초
    static func date(from string: String) throws -> Date {
        guard let date = try? self.style.parse(string) else {
            throw ShouldIBuyRemoteError.invalidDateTime(string)
        }

        return date
    }

    /// 서버의 `yyyy-MM-dd'T'HH:mm:ss` 형식. 한국은 서머타임이 없어 시간대를 UTC+9로 고정한다.
    private static var style: Date.ISO8601FormatStyle {
        Date.ISO8601FormatStyle(timeZone: TimeZone(secondsFromGMT: 9 * 60 * 60) ?? .gmt)
            .year().month().day()
            .time(includingFractionalSeconds: false)
    }
}
