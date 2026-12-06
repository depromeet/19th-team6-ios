import Combine
import Foundation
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

    /// 보고 있는 살까말까 글의 식별자. 카드를 넘기면 스크롤 뷰가 바꾼다. 탭을 바꿔도 유지한다. 글이 없으면 `nil`.
    var currentPostID: ShouldIBuyPost.ID?

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var posts: [ShouldIBuyPost] = []

    /// 상세로 이동할 글의 식별자. 값이 있으면 그 글의 상세가 push된 상태이고, 상세에서 돌아오면 `nil`이 된다.
    public var selectedPostID: ShouldIBuyPost.ID?

    /// 투표나 취소의 결과 목록을 기다리는 글. 누른 순간의 득표 정보를 들고 있다가, 그 글의 득표 정보가 달라진 목록을 받으면 지운다.
    /// 이 글의 투표 버튼 탭은 그때까지 무시한다.
    @ObservationIgnored private var pendingVoteStatuses: [ShouldIBuyPost.ID: VoteStatus] = [:]

    /// 글 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroups: any FetchMyGroupsUseCase

    /// 투표 중인 글 목록을 구독하는 UseCase.
    private let observeVotingPosts: any ObserveVotingPostsUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// UseCase를 받아 만들고, 글 목록 구독과 그룹 불러오기를 시작한다.
    public init(
        fetchMyGroups: any FetchMyGroupsUseCase,
        observeVotingPosts: any ObserveVotingPostsUseCase,
        vote: any VoteUseCase
    ) {
        self.fetchMyGroups = fetchMyGroups
        self.observeVotingPosts = observeVotingPosts
        self.vote = vote
        self.bindPosts()
    }

    /// 글 목록 구독을 시작한다. 목록은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bindPosts() {
        self.observeVotingPosts.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] posts in
                MainActor.assumeIsolated { self?.postsDidChange(posts) }
            }
            .store(in: &self.cancellables)
    }

    /// 아직 안 불러왔으면 그룹을 가져온다. 글 목록은 구독으로 받는다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        guard !self.hasLoaded else { return }
        self.hasLoaded = true

        guard let groups = try? await self.fetchMyGroups.execute() else { return }
        self.groups = groups
    }

    /// 구독으로 글 목록을 받았을 때. 목록을 바꾸고, 보고 있는 글이 없어졌으면 첫 글로 옮긴다.
    /// 득표 정보가 달라진 글은 응답을 기다리던 표시를 지운다.
    private func postsDidChange(_ posts: [ShouldIBuyPost]) {
        self.posts = posts
        if let currentPostID, posts.contains(where: { $0.id == currentPostID }) {
            // 보고 있는 글이 그대로 있으면 위치를 유지한다.
        } else {
            self.currentPostID = posts.first?.id
        }
        for (postID, status) in self.pendingVoteStatuses where posts.first(where: { $0.id == postID })?.voteStatus != status {
            self.pendingVoteStatuses[postID] = nil
        }
    }

    /// 탭을 고른다.
    func selectTab(_ tab: GroupHomeTab) {
        self.selectedTab = tab
    }

    /// 카드를 눌렀을 때 그 글의 상세로 이동한다.
    func cardTapped(postID: ShouldIBuyPost.ID) {
        self.selectedPostID = postID
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 결과 목록을 기다리는 글의 탭은 무시한다. 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: VoteStatus.Choice, postID: ShouldIBuyPost.ID) async {
        guard let post = self.posts.first(where: { $0.id == postID }),
              self.pendingVoteStatuses[postID] == nil else { return }
        self.pendingVoteStatuses[postID] = post.voteStatus

        do {
            try await self.vote.execute(postID: postID, choice: choice, currentChoice: post.voteStatus.myChoice)
        } catch {
            self.pendingVoteStatuses[postID] = nil
        }
    }

    /// 살까말까 글 작성을 시작한다. 작성 화면이 생기면 연결한다.
    func startWritingPost() {}
}

// MARK: - 페이저 표시 값

extension GroupHomeViewModel {

    /// page control이 가리키는 글 순번(0부터). 찾지 못하면 0.
    var currentPostIndex: Int {
        self.posts.firstIndex { $0.id == self.currentPostID } ?? 0
    }
}
