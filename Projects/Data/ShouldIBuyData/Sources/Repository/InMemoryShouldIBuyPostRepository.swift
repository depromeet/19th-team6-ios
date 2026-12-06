import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPostRepository

/// 살까말까 글 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다. (서버에서 해줘야 하는 로직을 여기서 하다보니, 코드가 더러워질 수 밖에 없는듯 함.)
/// 앱을 다시 켜면 처음 받은 글 목록으로 돌아간다.
public actor InMemoryShouldIBuyPostRepository {

    /// 들고 있는 글 목록. 투표와 취소가 반영된다.
    private var posts: [ShouldIBuyPost]

    /// 처음 글 목록을 받아 만든다.
    public init(posts: [ShouldIBuyPost]) {
        self.posts = posts
    }

    /// 글의 위치를 찾는다. 없으면 오류를 던진다.
    private func index(of postID: String) throws -> Int {
        guard let index = self.posts.firstIndex(where: { $0.id == postID }) else {
            throw InMemoryShouldIBuyPostRepositoryError.postNotFound(postID: postID)
        }
        return index
    }

    /// 득표 정보의 한 선택지 득표 수에 값을 더한 결과를 돌려준다.
    private func adding(_ amount: Int, to choice: VoteTally.Choice, in tally: VoteTally) -> VoteTally {
        var tally = tally
        switch choice {
        case .left:
            tally.leftCount += amount
        case .right:
            tally.rightCount += amount
        }
        return tally
    }
}

// MARK: - ShouldIBuyPostRepository

extension InMemoryShouldIBuyPostRepository: ShouldIBuyPostRepository {

    /// 들고 있는 글 목록을 돌려준다.
    public func fetchVotingPosts() async throws -> [ShouldIBuyPost] {
        self.posts
    }

    /// 이전 표가 있으면 빼고 고른 쪽에 더한다. 이미 같은 쪽에 투표했으면 그대로 돌려준다.
    public func vote(postID: String, choice: VoteTally.Choice) async throws -> VoteTally {
        let index = try self.index(of: postID)
        var tally = self.posts[index].tally
        guard tally.myChoice != choice else { return tally }

        if let previousChoice = tally.myChoice {
            tally = self.adding(-1, to: previousChoice, in: tally)
        }
        tally = self.adding(1, to: choice, in: tally)
        tally.myChoice = choice
        self.posts[index].tally = tally
        return tally
    }

    /// 내 선택 쪽에서 표를 빼고 내 선택을 지운다. 투표 전이면 그대로 돌려준다.
    public func cancelVote(postID: String) async throws -> VoteTally {
        let index = try self.index(of: postID)
        var tally = self.posts[index].tally
        guard let myChoice = tally.myChoice else { return tally }

        tally = self.adding(-1, to: myChoice, in: tally)
        tally.myChoice = nil
        self.posts[index].tally = tally
        return tally
    }
}

// MARK: - InMemoryShouldIBuyPostRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyPostRepositoryError: Error {

    /// 저장소에 없는 글이다.
    case postNotFound(postID: String)
}
