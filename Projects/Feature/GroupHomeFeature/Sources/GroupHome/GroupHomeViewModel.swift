import Observation

import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 토글에서 선택한 탭. 바꿀 때는 `tabButtonTapped`를 거친다.
    private(set) var selectedTab = GroupHomeTab.shouldIBuy

    /// 보고 있는 살까말까 글의 식별자. 카드를 넘기면 스크롤 뷰가 바꾼다. 탭을 바꿔도 유지한다. 글이 없으면 `nil`.
    var currentPostID: ShouldIBuyPost.ID?

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var posts: [ShouldIBuyPost] = []

    /// 투표나 취소 응답을 기다리는 글의 식별자. 이 글의 투표 버튼 탭은 응답이 올 때까지 무시한다.
    private var votingPostIDs: Set<ShouldIBuyPost.ID> = []

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroupsUseCase: any FetchMyGroupsUseCase

    /// 투표 중인 글을 가져오는 UseCase.
    private let fetchVotingPostsUseCase: any FetchVotingPostsUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let voteUseCase: any VoteUseCase

    /// UseCase를 받아 만들고, 화면에 보여 줄 데이터를 불러오기 시작한다.
    public init(
        fetchMyGroupsUseCase: any FetchMyGroupsUseCase,
        fetchVotingPostsUseCase: any FetchVotingPostsUseCase,
        voteUseCase: any VoteUseCase
    ) {
        self.fetchMyGroupsUseCase = fetchMyGroupsUseCase
        self.fetchVotingPostsUseCase = fetchVotingPostsUseCase
        self.voteUseCase = voteUseCase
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
    /// 투표인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 응답을 기다리는 글의 탭은 무시한다. 응답을 받은 뒤 득표 정보를 바꾸고, 실패하면 아무것도 바꾸지 않는다.
    func voteButtonTapped(_ choice: VoteTally.Choice, postID: ShouldIBuyPost.ID) async {
        guard let post = self.posts.first(where: { $0.id == postID }),
              self.votingPostIDs.insert(postID).inserted else { return }
        defer { self.votingPostIDs.remove(postID) }

        guard let tally = try? await self.voteUseCase.execute(
            postID: postID,
            choice: choice,
            currentChoice: post.tally.myChoice
        ),
              let index = self.posts.firstIndex(where: { $0.id == postID }) else { return }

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
