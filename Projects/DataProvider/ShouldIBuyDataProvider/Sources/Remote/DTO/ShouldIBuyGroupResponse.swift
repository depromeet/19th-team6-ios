import Foundation

import GroupDomain

// MARK: - ShouldIBuyGroupResponse

/// 글이 올라온 그룹. 댓글 작성자가 속한 그룹에 쓴다.
struct ShouldIBuyGroupResponse: Decodable, Sendable {

    /// 그룹 ID.
    let groupId: Int64

    /// 방 이름.
    let name: String

    /// 썸네일 주소. 없으면 `nil`이다.
    let thumbnailUrl: URL?
}

// MARK: - 도메인 변환

extension ShouldIBuyGroupResponse {

    /// 그룹 요약으로 바꾼다.
    func toDomain() -> GroupSummary {
        GroupSummary(id: self.groupId, name: self.name, thumbnailURL: self.thumbnailUrl)
    }
}
