import Combine
import Foundation

// MARK: - ObservePostUseCase

/// 살까말까 글 하나를 구독하는 규약.
public protocol ObservePostUseCase: Sendable {

    /// 글 하나를 구독한다. 구독하는 순간 지금 글을 받고, 그 글이 바뀔 때만 다시 받는다. 목록에 글이 없으면 `nil`을 받는다.
    func execute(postID: ShouldIBuyPost.ID) -> AnyPublisher<ShouldIBuyPost?, Never>
}

// MARK: - ObservePostUseCaseImpl

/// 저장소의 글 하나를 구독하게 하는 구현.
public struct ObservePostUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - ObservePostUseCase

extension ObservePostUseCaseImpl: ObservePostUseCase {

    /// 저장소의 글 하나를 구독한다.
    public func execute(postID: ShouldIBuyPost.ID) -> AnyPublisher<ShouldIBuyPost?, Never> {
        self.repository.postPublisher(postID: postID)
    }
}
