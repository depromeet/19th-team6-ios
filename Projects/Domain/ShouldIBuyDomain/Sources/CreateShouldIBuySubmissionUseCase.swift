import Foundation

// MARK: - CreateShouldIBuySubmissionUseCase

/// 살까말까 작성본을 등록하는 유즈케이스.
public protocol CreateShouldIBuySubmissionUseCase: Sendable {

    /// 입력을 검증하고 작성 결과를 등록한다.
    func execute(_ draft: ShouldIBuy) async throws
}

// MARK: - CreateShouldIBuySubmissionUseCaseImpl

/// 작성본을 저장 모델로 변환해 저장소에 전달한다.
public struct CreateShouldIBuySubmissionUseCaseImpl {

    /// 작성 결과를 보관하는 저장소
    private let repository: any ShouldIBuySubmissionRepository

    /// 등록할 작성 결과를 저장할 구현을 받는다.
    public init(repository: any ShouldIBuySubmissionRepository) {
        self.repository = repository
    }
}

// MARK: - CreateShouldIBuySubmissionUseCase

extension CreateShouldIBuySubmissionUseCaseImpl: CreateShouldIBuySubmissionUseCase {

    /// 활성 유형의 상품과 공개 대상, 마감 시각을 확정한다.
    public func execute(_ draft: ShouldIBuy) async throws {
        guard draft.canPublish, let duration = draft.duration else {
            throw CreateShouldIBuySubmissionError.incompleteDraft
        }

        var destinations = draft.groupIDs.sorted().map(ShouldIBuySubmission.Destination.group)
        if draft.isCommunitySelected {
            destinations.append(.community)
        }

        let items: [ShouldIBuy.Item] = switch draft.kind {
        case .single:
            [draft.singleItem]
        case .comparison:
            [draft.firstItem, draft.secondItem]
        }
        let now = Date.now
        let submission = ShouldIBuySubmission(
            kind: draft.kind,
            title: draft.title.trimmingCharacters(in: .whitespacesAndNewlines),
            body: draft.body,
            items: items,
            createdAt: now,
            closesAt: now.addingTimeInterval(TimeInterval(duration.rawValue * 3600)),
            destinations: destinations
        )
        try await self.repository.save(submission)
    }
}

// MARK: - CreateShouldIBuySubmissionError

/// 작성본을 등록하지 못했을 때 발생하는 오류
private enum CreateShouldIBuySubmissionError: Error {

    /// 작성에 필요한 입력이 빠져있는 경우
    case incompleteDraft
}
