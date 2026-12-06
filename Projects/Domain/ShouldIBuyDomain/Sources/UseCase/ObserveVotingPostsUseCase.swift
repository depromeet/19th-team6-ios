import Combine
import Foundation

// MARK: - ObserveVotingPostsUseCase

/// 투표 중인 살까말까 목록을 구독하는 규약.
public protocol ObserveVotingPostsUseCase: Sendable {

    /// 투표 중인 글 목록을 구독한다. 구독하는 순간 지금 목록을 받고, 글이 바뀔 때마다 바뀐 목록을 받는다.
    func execute() -> AnyPublisher<[ShouldIBuyPost], Never>
}

// MARK: - ObserveVotingPostsUseCaseImpl

/// 저장소의 글 목록을 그대로 구독하게 하는 구현.
public struct ObserveVotingPostsUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - ObserveVotingPostsUseCase

extension ObserveVotingPostsUseCaseImpl: ObserveVotingPostsUseCase {

    /// 저장소의 글 목록을 구독한다.
    public func execute() -> AnyPublisher<[ShouldIBuyPost], Never> {
        self.repository.postsPublisher()
    }
}
