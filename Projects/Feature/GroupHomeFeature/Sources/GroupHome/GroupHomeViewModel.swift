import Observation

import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 토글에서 선택한 탭.
    private(set) var selectedTab = GroupHomeTab.shouldIBuy

    /// 현재 보고 있는 살까말까 카드의 인덱스.
    /// 카드를 넘기면 갱신되고, 탭을 바꿔도 유지된다.
    var currentPostIndex = 0

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var posts: [ShouldIBuyPost] = []

    /// 투표나 취소 응답을 기다리는 글의 식별자. 이 글의 투표 버튼 탭은 응답이 올 때까지 무시한다.
    private var votingPostIDs: Set<ShouldIBuyPost.ID> = []

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroups: any FetchMyGroupsUseCase

    /// 투표 중인 글을 가져오는 UseCase.
    private let fetchVotingPosts: any FetchVotingPostsUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// UseCase를 받아 만든다.
    public init(
        fetchMyGroups: any FetchMyGroupsUseCase,
        fetchVotingPosts: any FetchVotingPostsUseCase,
        vote: any VoteUseCase
    ) {
        self.fetchMyGroups = fetchMyGroups
        self.fetchVotingPosts = fetchVotingPosts
        self.vote = vote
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
    }

    /// 방금 등록한 글을 맨 앞에 표시한다.
    public func showPublishedPost(_ post: ShouldIBuyPost) {
        self.posts.removeAll { $0.id == post.id }
        self.posts.insert(post, at: 0)
        self.currentPostIndex = 0
        self.selectedTab = .shouldIBuy
    }
}

// MARK: - 페이저 표시 값

extension GroupHomeViewModel {

    /// 카드 덱의 인덱스 자리에 놓을 글. 첫 글 앞이나 마지막 글 뒤면 `nil`이라 덱이 거기서 멈춘다.
    func post(at index: Int) -> ShouldIBuyPost? {
        self.posts.indices.contains(index) ? self.posts[index] : nil
    }
}
