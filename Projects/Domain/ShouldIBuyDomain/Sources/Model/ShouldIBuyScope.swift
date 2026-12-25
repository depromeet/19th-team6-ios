/// 살까말까 목록을 나누는 범위. 어느 쪽이든 투표 중인 글만 담는다.
public enum ShouldIBuyScope: CaseIterable, Sendable {

    /// 내 그룹들에 올라온 남의 글.
    case group

    /// 내가 올린 글.
    case mine
}
