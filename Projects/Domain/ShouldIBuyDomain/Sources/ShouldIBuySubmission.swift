import Foundation

// MARK: - ShouldIBuySubmission

/// 등록할 살까말까 투표와 공개 대상의 스냅샷입니다.
public struct ShouldIBuySubmission {

    /// 투표의 공개 대상입니다.
    public enum Destination {

        /// 선택한 그룹에 공개합니다.
        case group(String)

        /// 커뮤니티에 공개합니다.
        case community
    }

    /// 등록한 투표의 형식입니다.
    public let kind: ShouldIBuy.Kind

    /// 등록한 투표의 제목입니다.
    public let title: String

    /// 등록한 투표의 내용입니다.
    public let body: String

    /// 선택한 투표 형식에 포함되는 상품입니다.
    public let items: [ShouldIBuy.Item]

    /// 등록 시각입니다.
    public let createdAt: Date

    /// 투표 마감 시각입니다.
    public let closesAt: Date

    /// 선택한 공개 대상입니다.
    public let destinations: [Destination]
}

// MARK: - Sendable

extension ShouldIBuySubmission: Sendable {}

// MARK: - ShouldIBuySubmission.Destination + Sendable

extension ShouldIBuySubmission.Destination: Sendable {}

// MARK: - ShouldIBuySubmissionRepository

/// 살까말까 작성 결과를 저장하는 Domain 규약입니다.
public protocol ShouldIBuySubmissionRepository: Sendable {

    /// 선택한 공개 대상과 함께 작성 결과를 저장합니다.
    func save(_ submission: ShouldIBuySubmission) async throws
}
