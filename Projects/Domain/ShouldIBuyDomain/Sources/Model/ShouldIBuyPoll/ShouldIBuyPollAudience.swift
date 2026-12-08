import Foundation

// MARK: - ShouldIBuyPollAudience

/// 등록한 구매 고민 투표의 공개 대상입니다.
public enum ShouldIBuyPollAudience {

    /// 식별자로 지정한 그룹에 공개합니다.
    case group(String)

    /// 커뮤니티에 공개합니다.
    case community

    /// 공개 대상에 필요한 식별자가 있는지 확인합니다.
    var hasRequiredIdentifier: Bool {
        switch self {
        case let .group(groupID):
            !groupID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .community:
            true
        }
    }
}

// MARK: - Sendable

extension ShouldIBuyPollAudience: Sendable {}
