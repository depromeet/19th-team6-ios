import Foundation

import GroupDomain

/// 목록과 생성·입장 응답에서 그룹 요약에 필요한 필드만 읽는다.
struct GroupResponse: Decodable {

    /// 서버가 생성한 방 번호다.
    let id: Int64
    /// 목록에 표시할 방 이름이다.
    let name: String
    /// 기본 사진이면 nil이다.
    let thumbnailUrl: String?

    /// 서버의 숫자 ID를 기존 그룹 식별자로 변환한다. 예를 들어 42는 "42"가 된다.
    func toDomain() -> GroupSummary {
        GroupSummary(id: String(self.id), name: self.name, thumbnailURL: self.thumbnailUrl.flatMap { URL(string: $0) })
    }
}
