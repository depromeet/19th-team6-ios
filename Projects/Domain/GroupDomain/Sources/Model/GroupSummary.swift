import Foundation

// MARK: - GroupSummary

/// 목록에 보여 주는 그룹의 요약 정보.
public struct GroupSummary: Identifiable, Sendable {

    /// 그룹을 구분하는 식별자.
    public let id: String

    /// 그룹 이름.
    public let name: String

    /// 그룹 썸네일 이미지 주소. 없으면 기본 이미지를 보여 준다.
    public let thumbnailURL: URL?

    /// 안 읽은 메시지 수. 0이면 뱃지를 보여 주지 않는다.
    public let unreadCount: Int

    /// 그룹 요약을 만든다.
    public init(id: String, name: String, thumbnailURL: URL?, unreadCount: Int = 0) {
        self.id = id
        self.name = name
        self.thumbnailURL = thumbnailURL
        self.unreadCount = unreadCount
    }
}
