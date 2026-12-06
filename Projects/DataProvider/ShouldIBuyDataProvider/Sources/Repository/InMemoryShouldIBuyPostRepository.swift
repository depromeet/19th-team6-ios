import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPostRepository

/// 살까말까 글 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 글 목록 하나를 원본으로 두고, 투표나 취소가 오면 목록 안에서 해당 글만 바꿔 다시 내보낸다.
/// 앱을 다시 켜면 처음 받은 글 목록으로 돌아간다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
/// 서버 API가 생기면 `RemoteShouldIBuyPostRepository`로 바꾸고, 이 저장소는 데모용으로만 남기거나 지운다.
public struct InMemoryShouldIBuyPostRepository: @unchecked Sendable {

    /// 글 목록 원본. 값을 바꾸면 구독하는 쪽이 바뀐 목록을 받는다.
    private let subject: CurrentValueSubject<[ShouldIBuyPost], Never>

    /// 목록을 읽고 바꾸는 동안 다른 스레드가 끼어들지 못하게 하는 잠금. 복사해도 같은 잠금을 쓴다.
    private let lock = NSLock()

    /// 샘플 글을 들고 시작한다.
    public init() {
        self.init(posts: Self.samplePosts)
    }

    /// 처음 글 목록을 받아 만든다.
    public init(posts: [ShouldIBuyPost]) {
        self.subject = CurrentValueSubject(posts)
    }

    /// 글 하나의 투표 현황을 바꿔 목록을 다시 내보낸다. 바뀌지 않으면 내보내지 않는다. 없는 글이면 오류를 던진다.
    private func updateStatus(postID: ShouldIBuyPost.ID, _ transform: (VoteStatus) -> VoteStatus) throws {
        self.lock.lock()
        defer { self.lock.unlock() }

        var posts = self.subject.value
        guard let index = posts.firstIndex(where: { $0.id == postID }) else {
            throw InMemoryShouldIBuyPostRepositoryError.postNotFound(postID: postID)
        }
        let status = transform(posts[index].voteStatus)
        guard status != posts[index].voteStatus else { return }

        posts[index].voteStatus = status
        self.subject.send(posts)
    }

    /// 내 표를 지금 선택에서 빼고 새 선택에 더한 투표 현황을 만든다.
    private func moveMyVote(in status: VoteStatus, to newChoice: VoteStatus.Choice?) -> VoteStatus {
        var firstCount = status.firstCount
        var secondCount = status.secondCount
        switch status.myChoice {
        case .first:
            firstCount -= 1
        case .second:
            secondCount -= 1
        case nil:
            break
        }
        switch newChoice {
        case .first:
            firstCount += 1
        case .second:
            secondCount += 1
        case nil:
            break
        }
        return VoteStatus(firstCount: firstCount, secondCount: secondCount, myChoice: newChoice)
    }
}

// MARK: - ShouldIBuyPostRepository

extension InMemoryShouldIBuyPostRepository: ShouldIBuyPostRepository {

    /// 글 목록을 구독한다. 구독하는 순간 지금 목록을 받는다.
    public func postsPublisher() -> AnyPublisher<[ShouldIBuyPost], Never> {
        self.subject.eraseToAnyPublisher()
    }

    /// 목록에서 글 하나만 골라 구독한다. 같은 글이면 다시 주지 않고, 목록에 없으면 `nil`을 준다.
    public func postPublisher(postID: ShouldIBuyPost.ID) -> AnyPublisher<ShouldIBuyPost?, Never> {
        self.subject
            .map { posts in posts.first { $0.id == postID } }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    /// 고른 쪽에 표를 더한다. 이미 투표했으면 아무것도 바꾸지 않는다.
    public func vote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws {
        try self.updateStatus(postID: postID) { status in
            guard status.myChoice == nil else { return status }

            return self.moveMyVote(in: status, to: choice)
        }
    }

    /// 내 선택 쪽에서 표를 빼고 고른 쪽에 더한다. 투표 전이거나 같은 쪽이면 아무것도 바꾸지 않는다.
    public func changeVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws {
        try self.updateStatus(postID: postID) { status in
            guard let myChoice = status.myChoice, myChoice != choice else { return status }

            return self.moveMyVote(in: status, to: choice)
        }
    }

    /// 내 선택 쪽에서 표를 빼고 내 선택을 지운다. 내 선택이 취소하려는 선택지와 다르면 아무것도 바꾸지 않는다.
    public func cancelVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws {
        try self.updateStatus(postID: postID) { status in
            guard status.myChoice == choice else { return status }

            return self.moveMyVote(in: status, to: nil)
        }
    }
}

// MARK: - InMemoryShouldIBuyPostRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyPostRepositoryError: Error {

    /// 저장소에 없는 글이다.
    case postNotFound(postID: ShouldIBuyPost.ID)
}
