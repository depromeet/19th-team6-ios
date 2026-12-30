import GroupDomain

/// 생성과 입장의 공통 요청 상태다. 성공한 그룹은 화면을 닫을 때 전달한다.
enum ChatEntryRequest {

    case ready
    case submitting
    case failed(Failure)
    case succeeded(GroupSummary)

    enum Failure: String {

        case photo = "사진을 올리지 못했어요. 다시 시도하거나 기본 사진을 선택해주세요."
        case confirmationUnavailable = "채팅방 생성 결과를 확인하지 못했어요. 다시 만들기 전에 채팅방 목록을 확인해주세요."
        case create = "채팅방을 만들지 못했어요. 다시 시도해주세요."
        case join = "채팅방에 들어가지 못했어요. 다시 시도해주세요."
    }

    var failureMessage: String? {
        guard case let .failed(reason) = self else { return nil }
        return reason.rawValue
    }

    mutating func dismissFailure() {
        if self.hasFailed { self = .ready }
    }

    /// 처리 중이거나 이미 완료된 요청은 다시 보낼 수 없다.
    var canSubmit: Bool {
        if case .ready = self { return true }
        return false
    }

    /// 요청이 실패한 경우에만 재시도 안내를 표시한다.
    var hasFailed: Bool {
        if case .failed = self { return true }
        return false
    }

    /// 성공한 경우에만 해당 그룹을 반환한다.
    var group: GroupSummary? {
        guard case let .succeeded(group) = self else {
            return nil
        }

        return group
    }
}
