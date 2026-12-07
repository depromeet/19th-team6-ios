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

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroupsUseCase: any FetchMyGroupsUseCase

    /// 투표 중인 글을 가져오는 UseCase.
    private let fetchVotingPostsUseCase: any FetchVotingPostsUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let voteUseCase: any VoteUseCase

    /// UseCase를 받아 만든다.
    public init(
        fetchMyGroupsUseCase: any FetchMyGroupsUseCase,
        fetchVotingPostsUseCase: any FetchVotingPostsUseCase,
        voteUseCase: any VoteUseCase
    ) {
        self.fetchMyGroupsUseCase = fetchMyGroupsUseCase
        self.fetchVotingPostsUseCase = fetchVotingPostsUseCase
        self.voteUseCase = voteUseCase
    }

    /// 아직 안 불러왔으면 그룹과 투표 중인 글을 동시에 가져온다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        // TODO: 서버 도입 후 불러오는 도중 취소·실패하면 다시 불러오게 하기 (상태 enum 고려)
        guard !self.hasLoaded else { return }
        self.hasLoaded = true

        async let fetchedGroups = self.fetchMyGroupsUseCase.execute()
        async let fetchedPosts = self.fetchVotingPostsUseCase.execute()

        // TODO: 서버 도입 후 그룹과 글의 실패를 나눠 처리하기 (공통 에러 처리 논의 필요)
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
    /// 응답을 기다리는 글의 탭은 무시한다. 응답을 받은 뒤 투표 현황을 바꾸고, 실패하면 아무것도 바꾸지 않는다.
    func voteButtonTapped(_ choice: VoteStatus.Choice, postID: ShouldIBuyPost.ID) async {
        guard let post = self.posts.first(where: { $0.id == postID }),
              self.votingPostIDs.insert(postID).inserted else { return }
        defer { self.votingPostIDs.remove(postID) }

        // TODO: 서버 도입 후 낙관적 업데이트 적용하기 (먼저 반영하고 실패하면 되돌리기)
        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기
        guard let status = try? await self.voteUseCase.execute(
            postID: postID,
            choice: choice,
            currentChoice: post.voteStatus.myChoice
        ),
              let index = self.posts.firstIndex(where: { $0.id == postID }) else { return }

        self.posts[index].voteStatus = status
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
