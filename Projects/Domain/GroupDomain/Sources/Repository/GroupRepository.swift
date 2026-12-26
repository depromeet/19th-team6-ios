import Foundation

// MARK: - GroupRepository

/// 그룹 데이터를 가져오는 저장소 규약.
public protocol GroupRepository: Sendable {

    /// 내가 속한 그룹을 가져온다.
    func fetchMyGroups() async throws -> [GroupSummary]

    /// 새 그룹을 만들고 내 그룹 목록에 추가한다.
    func create(draft: GroupDraft) async throws -> GroupSummary

    /// 초대받은 그룹에 가입한다. 코드에 해당하는 그룹이 없으면 nil이다.
    func join(inviteCode: String) async throws -> GroupSummary?
}
