import Foundation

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

    /// 샘플 글을 들고 시작한다.
    public init() {
        self.init(posts: Self.samplePosts)
    }

    /// 처음 글 목록을 받아 만든다.
    public init(posts: [ShouldIBuyPost]) {
        self.posts = posts
    }

    /// 등록한 투표의 상품 구성을 글의 투표 종류로 바꾼다.
    private func makeVoteType(from products: ShouldIBuyPollProducts) throws -> ShouldIBuyPost.VoteType {
        switch products {
        case let .singleProduct(product):
            try .single(self.makeProduct(from: product))
        case let .productComparison(productA, productB):
            try .choice(optionA: self.makeProduct(from: productA), optionB: self.makeProduct(from: productB))
        }
    }

    /// 등록한 상품을 글의 상품으로 바꾼다. 사진은 임시 파일로 저장해 그 주소를 쓴다.
    private func makeProduct(from product: ShouldIBuyProduct) throws -> ShouldIBuyPost.Product {
        var imageURL: URL?
        if let photoData = product.photoData {
            let fileURL = URL.temporaryDirectory.appending(path: UUID().uuidString)
            try photoData.write(to: fileURL)
            imageURL = fileURL
        }
        return ShouldIBuyPost.Product(imageURL: imageURL, price: product.priceInWon ?? 0)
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
        self.posts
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

// MARK: - ShouldIBuyPollRepository

extension InMemoryShouldIBuyPostRepository: ShouldIBuyPollRepository {

    /// 등록한 투표를 공개 그룹마다 글 하나로 바꿔 맨 앞에 넣는다.
    /// 커뮤니티는 아직 보여 줄 화면이 없어 건너뛴다.
    public func save(_ shouldIBuyPoll: ShouldIBuyPoll) async throws {
        let voteType = try self.makeVoteType(from: shouldIBuyPoll.pollProducts)
        let newPosts = shouldIBuyPoll.pollAudiences.compactMap { audience -> ShouldIBuyPost? in
            guard case let .group(groupID) = audience else { return nil }
            return ShouldIBuyPost(
                id: UUID().uuidString,
                author: ShouldIBuyPost.Author(id: "me", nickname: "홍길동", profileImageURL: nil),
                groupID: groupID,
                groupName: "",
                commentCount: 0,
                voteType: voteType,
                title: shouldIBuyPoll.pollTitle,
                content: shouldIBuyPoll.pollDescription,
                voteStatus: VoteStatus(firstCount: 0, secondCount: 0)
            )
        }
        self.posts.insert(contentsOf: newPosts, at: 0)
    }
}

// MARK: - InMemoryShouldIBuyPostRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyPostRepositoryError: Error {

    /// 저장소에 없는 글이다.
    case postNotFound(postID: ShouldIBuyPost.ID)
}
