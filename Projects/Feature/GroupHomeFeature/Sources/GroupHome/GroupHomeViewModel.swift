import Observation

import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 토글에서 선택한 탭.
    public var selectedTab = GroupHomeTab.shouldIBuy

    /// 보고 있는 살까말까 글의 식별자. 카드를 넘기면 스크롤 뷰가 바꾼다. 탭을 바꿔도 유지한다. 글이 없으면 `nil`.
    var currentPostID: ShouldIBuyPost.ID?

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var posts: [ShouldIBuyPost] = []

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroupsUseCase: any FetchMyGroupsUseCase

    /// 투표 중인 글을 가져오는 UseCase.
    private let fetchVotingPostsUseCase: any FetchVotingPostsUseCase

    /// 투표하는 UseCase.
    private let voteUseCase: any VoteUseCase

    /// 투표를 취소하는 UseCase.
    private let cancelVoteUseCase: any CancelVoteUseCase

    /// UseCase를 받아 만들고, 화면에 보여 줄 데이터를 불러오기 시작한다.
    public init(
        fetchMyGroupsUseCase: any FetchMyGroupsUseCase,
        fetchVotingPostsUseCase: any FetchVotingPostsUseCase,
        voteUseCase: any VoteUseCase,
        cancelVoteUseCase: any CancelVoteUseCase
    ) {
        self.fetchMyGroupsUseCase = fetchMyGroupsUseCase
        self.fetchVotingPostsUseCase = fetchVotingPostsUseCase
        self.voteUseCase = voteUseCase
        self.cancelVoteUseCase = cancelVoteUseCase
        Task { await self.viewDidLoad() }
    }

    /// 화면을 처음 불러올 때 그룹과 투표 중인 글을 동시에 가져온다.
    func viewDidLoad() async {
        async let fetchedGroups = self.fetchMyGroupsUseCase.execute()
        async let fetchedPosts = self.fetchVotingPostsUseCase.execute()

        guard let result = try? await (groups: fetchedGroups, posts: fetchedPosts) else { return }

        self.groups = result.groups
        self.posts = result.posts
        self.currentPostID = result.posts.first?.id
    }

    /// 탭 버튼을 눌렀을 때 선택을 바꾼다.
    func tabButtonTapped(_ tab: GroupHomeTab) {
        self.selectedTab = tab
    }

    /// 투표 버튼(사 / 사지마, A / B)을 눌렀을 때.
    /// 내가 고른 버튼을 다시 누르면 취소하고, 그 밖에는 투표한다(다른 쪽에 투표했으면 바꿔 투표).
    /// 응답을 받은 뒤 득표 정보를 바꾸고, 실패하면 아무것도 바꾸지 않는다.
    func voteButtonTapped(_ choice: VoteTally.Choice, post: ShouldIBuyPost) async {
        let isCancel = post.tally.myChoice == choice
        
        guard let tally = try? await (isCancel
            ? self.cancelVoteUseCase.execute(postID: post.id)
            : self.voteUseCase.execute(postID: post.id, choice: choice)),
              let index = self.posts.firstIndex(where: { $0.id == post.id }) else { return }
        
        self.posts[index].tally = tally
    }

    /// 살까말까 올리기 버튼을 눌렀을 때. 업로드 화면이 생기면 연결한다.
    func uploadButtonTapped() {}
}

// MARK: - 페이저 표시 값

extension GroupHomeViewModel {

    /// page control이 가리키는 글 순번(0부터). 찾지 못하면 0.
    var currentPostIndex: Int {
        self.posts.firstIndex { $0.id == self.currentPostID } ?? 0
    }
}
