import Foundation

import GroupDomain
import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPostRepository

/// 살까말까 글 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 앱을 다시 켜면 처음 받은 글 목록으로 돌아간다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
/// 서버 API가 생기면 `RemoteShouldIBuyPostRepository`로 바꾸고, 이 저장소는 데모용으로만 남기거나 지운다.
public actor InMemoryShouldIBuyPostRepository {

    /// 들고 있는 글 목록. 투표와 취소가 반영된다.
    private var posts: [ShouldIBuyPost]

    /// 카드에 생략된 사진과 링크, 전체 공개 대상을 유지한다.
    private var submissions: [String: VoteSubmission] = [:]

    /// 등록 시 그룹 홈 카드에 필요한 그룹 정보를 조회한다.
    private let groupRepository: (any GroupRepository)?

    /// 샘플 글로 시작하며 작성 화면에서는 그룹 홈과 그룹 저장소를 공유한다.
    public init(groupRepository: (any GroupRepository)? = nil) {
        self.init(posts: Self.samplePosts, groupRepository: groupRepository)
    }

    /// 처음 글 목록을 받아 만든다.
    public init(posts: [ShouldIBuyPost], groupRepository: (any GroupRepository)? = nil) {
        self.groupRepository = groupRepository
        self.posts = posts
    }

    /// 작성 화면과 같은 가입 목록 순서로 대표 그룹을 정한다.
    private func representativeGroup(for audience: VoteAudience) async throws -> GroupSummary? {
        guard !audience.ids.isEmpty else {
            return nil
        }

        guard let groups = try await self.groupRepository?.fetchMyGroups(),
              audience.ids.isSubset(of: groups.map(\.id)) else {
            throw InMemoryShouldIBuyPostRepositoryError.groupUnavailable
        }

        return groups.first { audience.ids.contains($0.id) }
    }

    /// 글의 위치를 찾는다. 없으면 오류를 던진다.
    private func index(of postID: ShouldIBuyPost.ID) throws -> Int {
        guard let index = self.posts.firstIndex(where: { $0.id == postID }) else {
            throw InMemoryShouldIBuyPostRepositoryError.postNotFound(postID: postID)
        }
        return index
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

    /// 들고 있는 글 목록을 돌려준다.
    public func fetchVotingPosts() async throws -> [ShouldIBuyPost] {
        self.posts.filter { (self.submissions[$0.id]?.closesAt ?? .distantFuture) > Date() }
    }

    /// 그룹 홈은 첫 사진과 대표 그룹만 보여 준다.
    public func create(_ submission: VoteSubmission) async throws -> ShouldIBuyPost {
        let group = try await self.representativeGroup(for: submission.audience)
        let id = UUID().uuidString
        let url = try submission.photos.first.map { data in
            let file = FileManager.default.temporaryDirectory.appendingPathComponent(id + ".jpg")
            try data.write(to: file, options: .atomic)
            return file
        }
        let post = ShouldIBuyPost(id: id, author: .init(id: "me", nickname: "나", profileImageURL: nil),
                                  groupID: group?.id ?? "community",
                                  groupName: group?.name ?? "커뮤니티",
                                  commentCount: 0, voteType: .single(.init(imageURL: url, price: submission.price)),
                                  title: submission.title, content: submission.content, voteStatus: .init(
                                      firstCount: 0,
                                      secondCount: 0
                                  ))
        self.submissions[id] = submission
        self.posts.insert(post, at: 0)
        return post
    }

    /// 고른 쪽에 표를 더한다. 이미 투표했으면 그대로 돌려준다.
    /// 서버의 집계를 흉내 낸 것이다. 실제 서버는 다른 사람의 표까지 반영한 투표 현황을 돌려준다.
    public func vote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus {
        let index = try self.index(of: postID)
        let status = self.posts[index].voteStatus
        guard status.myChoice == nil else { return status }

        let newStatus = self.moveMyVote(in: status, to: choice)
        self.posts[index].voteStatus = newStatus
        return newStatus
    }

    /// 내 선택 쪽에서 표를 빼고 고른 쪽에 더한다. 투표 전이거나 같은 쪽이면 그대로 돌려준다.
    /// 서버의 집계를 흉내 낸 것이다. 실제 서버는 다른 사람의 표까지 반영한 투표 현황을 돌려준다.
    public func changeVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus {
        let index = try self.index(of: postID)
        let status = self.posts[index].voteStatus
        guard let myChoice = status.myChoice, myChoice != choice else { return status }

        let newStatus = self.moveMyVote(in: status, to: choice)
        self.posts[index].voteStatus = newStatus
        return newStatus
    }

    /// 내 선택 쪽에서 표를 빼고 내 선택을 지운다. 내 선택이 취소하려는 선택지와 다르면 그대로 돌려준다.
    /// 서버의 집계를 흉내 낸 것이다. 실제 서버는 다른 사람의 표까지 반영한 투표 현황을 돌려준다.
    public func cancelVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus {
        let index = try self.index(of: postID)
        let status = self.posts[index].voteStatus
        guard status.myChoice == choice else { return status }

        let newStatus = self.moveMyVote(in: status, to: nil)
        self.posts[index].voteStatus = newStatus
        return newStatus
    }
}

// MARK: - InMemoryShouldIBuyPostRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyPostRepositoryError: Error {

    /// 선택한 그룹을 더 이상 조회할 수 없다.
    case groupUnavailable

    /// 저장소에 없는 글이다.
    case postNotFound(postID: ShouldIBuyPost.ID)
}
