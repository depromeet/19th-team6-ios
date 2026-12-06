import Foundation

// MARK: - FetchVotingPostsUseCase

/// 투표 중인 살까말까를 가져오는 규약.
public protocol FetchVotingPostsUseCase: Sendable {

    /// 내 그룹들에서 투표 중인 글을 가져온다.
    func execute() async throws -> [ShouldIBuyPost]
}

// MARK: - FetchVotingPostsUseCaseImpl

/// 저장소에서 투표 중인 글을 가져오는 구현.
public struct FetchVotingPostsUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - FetchVotingPostsUseCase

extension FetchVotingPostsUseCaseImpl: FetchVotingPostsUseCase {

    /// 저장소에서 투표 중인 글을 가져온다.
    public func execute() async throws -> [ShouldIBuyPost] {
        try await self.repository.fetchVotingPosts()
    }
}
