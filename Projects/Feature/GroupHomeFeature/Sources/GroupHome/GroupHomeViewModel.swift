import Observation
import SwiftUI

import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 토글에서 선택한 탭.
    private(set) var selectedTab = GroupHomeTab.shouldIBuy

    /// 보고 있는 살까말까 글의 식별자. 카드를 넘기면 스크롤 뷰가 바꾼다. 탭을 바꿔도 유지한다. 글이 없으면 `nil`.
    var currentPostID: ShouldIBuyPost.ID?

    /// 상단에 나열할 그룹.
    public private(set) var groups: [GroupSummary] = []

    public var isShowingCompose = false

    /// 투표 중인 살까말까.
    public private(set) var posts: [ShouldIBuyPost] = []

    /// 투표나 취소 응답을 기다리는 글의 식별자. 이 글의 투표 버튼 탭은 응답이 올 때까지 무시한다.
    private var votingPostIDs: Set<ShouldIBuyPost.ID> = []

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 상세로 연 글의 식별자. `nil`이면 상세가 닫혀 있다.
    var detailPostID: ShouldIBuyPost.ID?

    /// 방 목록이나 알림으로 연 채팅방의 식별자.
    public var openedGroupID: GroupSummary.ID?

    /// 알림을 눌렀을 때 그 살까말까 상세를 연다. 열려 있던 채팅방은 닫는다.
    public func openPost(id: ShouldIBuyPost.ID) {
        self.openedGroupID = nil
        self.detailPostID = id
    }

    /// 알림을 눌렀을 때 그 채팅방을 연다. 열려 있던 상세는 닫는다.
    public func openGroup(id: GroupSummary.ID) {
        self.detailPostID = nil
        self.openedGroupID = id
    }

    /// 상세 화면의 토스트 문구.
    var detailToastMessage: String?

    /// 글마다 댓글을 들고 있는 저장소.
    let commentStore = ShouldIBuyCommentStore()

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroups: any FetchMyGroupsUseCase

    /// 투표 중인 글을 가져오는 UseCase.
    private let fetchVotingPosts: any FetchVotingPostsUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 내 글의 투표를 마감하는 UseCase. 없으면 마감해도 저장소에는 남는다.
    private let closeVoting: (any CloseVotingUseCase)?

    /// UseCase를 받아 만든다.
    public init(
        fetchMyGroups: any FetchMyGroupsUseCase,
        fetchVotingPosts: any FetchVotingPostsUseCase,
        vote: any VoteUseCase,
        closeVoting: (any CloseVotingUseCase)? = nil
    ) {
        self.fetchMyGroups = fetchMyGroups
        self.fetchVotingPosts = fetchVotingPosts
        self.vote = vote
        self.closeVoting = closeVoting
    }

    /// 아직 안 불러왔으면 그룹과 투표 중인 글을 동시에 가져온다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        // TODO: 서버 도입 후 불러오는 도중 취소·실패하면 다시 불러오게 하기 (상태 enum 고려)
        guard !self.hasLoaded else { return }
        self.hasLoaded = true

        async let fetchedGroups = self.fetchMyGroups.execute()
        async let fetchedPosts = self.fetchVotingPosts.execute()

        // TODO: 서버 도입 후 그룹과 글의 실패를 나눠 처리하기 (공통 에러 처리 논의 필요)
        guard let result = try? await (groups: fetchedGroups, posts: fetchedPosts) else { return }

        self.groups = result.groups
        self.posts = result.posts
        self.currentPostID = result.posts.first?.id
    }

    /// 탭을 고른다.
    func selectTab(_ tab: GroupHomeTab) {
        self.selectedTab = tab
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 응답을 기다리는 글의 선택은 무시한다. 응답을 받은 뒤 투표 현황을 바꾸고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: VoteStatus.Choice, postID: ShouldIBuyPost.ID) async {
        guard let post = self.posts.first(where: { $0.id == postID }),
              self.votingPostIDs.insert(postID).inserted else { return }
        defer { self.votingPostIDs.remove(postID) }

        // TODO: 서버 도입 후 낙관적 업데이트 적용하기 (먼저 반영하고 실패하면 되돌리기)
        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기
        guard let status = try? await self.vote.execute(
            postID: postID,
            choice: choice,
            currentChoice: post.voteStatus.myChoice
        ),
              let index = self.posts.firstIndex(where: { $0.id == postID }) else { return }

        self.posts[index].voteStatus = status

        if let from = post.voteStatus.myChoice, let to = status.myChoice, from != to {
            self.commentStore.addVoteChange(from: from, to: to, post: self.posts[index])
        }
    }

    /// 살까말까 상세를 연다.
    func openDetail(postID: ShouldIBuyPost.ID) {
        self.detailPostID = postID
    }

    /// 상세로 연 글. 목록에 없으면 `nil`.
    var detailPost: ShouldIBuyPost? {
        self.posts.first { $0.id == self.detailPostID }
    }

    /// 아직 없는 기능을 눌렀을 때 상세에 토스트를 띄운다.
    func showComingSoon() {
        self.detailToastMessage = "준비 중이에요"
    }

    /// 상세로 연 내 글의 투표를 마감한다. 상세를 먼저 닫고, 닫히는 동안 그룹 홈 목록에서 뺀다.
    func closeVotingOfDetailPost() async {
        guard let postID = self.detailPostID else { return }
        try? await self.closeVoting?.execute(postID: postID)
        // 상세가 빈 화면으로 바뀌지 않게, 목록에서 빼기 전에 상세부터 닫는다.
        self.detailPostID = nil
        try? await Task.sleep(for: .milliseconds(350))
        guard let index = self.posts.firstIndex(where: { $0.id == postID }) else { return }
        withAnimation {
            self.posts.remove(at: index)
            if self.currentPostID == postID {
                self.currentPostID = self.posts.isEmpty
                    ? nil
                    : self.posts[min(index, self.posts.count - 1)].id
            }
        }
    }

    public func startWritingPost() {
        self.isShowingCompose = true
    }

    /// 저장소에서 글을 다시 읽는다. 보던 글은 남아 있으면 그대로 둔다.
    public func reloadPosts() async {
        guard let posts = try? await self.fetchVotingPosts.execute() else { return }
        self.posts = posts
        if !posts.contains(where: { $0.id == self.currentPostID }) {
            self.currentPostID = posts.first?.id
        }
    }

    public func didPublishPost(id: ShouldIBuyPost.ID) async {
        guard let posts = try? await self.fetchVotingPosts.execute() else { return }
        self.posts = posts
        self.selectedTab = .shouldIBuy
        self.currentPostID = id
    }
}

// MARK: - 페이저 표시 값

extension GroupHomeViewModel {

    /// page control이 가리키는 글 순번(0부터). 찾지 못하면 0.
    var currentPostIndex: Int {
        self.posts.firstIndex { $0.id == self.currentPostID } ?? 0
    }
}
