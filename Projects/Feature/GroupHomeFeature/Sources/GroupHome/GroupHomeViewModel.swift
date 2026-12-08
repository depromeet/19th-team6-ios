import Combine
import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 보고 있는 살까말까 글의 식별자. 카드를 넘기면 스크롤 뷰가 바꾼다. 글이 없으면 `nil`.
    var currentPostID: ShouldIBuyPost.ID?

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var posts: [ShouldIBuyPost] = []

    /// 이동 상태는 이 값 하나로만 나타낸다.
    private(set) var destination: Destination?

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

    /// 글 식별자로 상세 ViewModel을 만드는 클로저. 상세에 필요한 UseCase는 이 클로저를 만든 쪽이 안다.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuyPost.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 글 목록 구독을 시작한다. `destination`을 넣으면 그 화면으로 이동한 채 시작한다.
    public init(
        fetchMyGroups: any FetchMyGroupsUseCase,
        observeVotingPosts: any ObserveVotingPostsUseCase,
        vote: any VoteUseCase,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuyPost.ID) -> ShouldIBuyDetailViewModel,
        destination: Destination? = nil
    ) {
        self.fetchMyGroups = fetchMyGroups
        self.observeVotingPosts = observeVotingPosts
        self.vote = vote
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bindPosts()
        if let destination {
            self.show(destination)
        }
    }

    /// 글 목록 구독을 시작한다. 목록은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bindPosts() {
        self.observeVotingPosts.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] posts in
                self?.postsDidChange(posts)
            }
            .store(in: &self.cancellables)
    }

    /// 아직 안 불러왔으면 그룹을 가져온다. 글 목록은 구독으로 받는다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        guard !self.hasLoaded else { return }
        self.hasLoaded = true

        // TODO: 서버 연동 시 글 목록 요청 추가. 지금은 메모리 저장소라 구독만으로 받는다.

        guard let groups = try? await self.fetchMyGroups.execute() else { return }
        self.groups = groups
    }

    /// 구독으로 글 목록을 받았을 때. 목록을 바꾸고, 보고 있는 글이 없어졌으면 첫 글로 옮긴다.
    private func postsDidChange(_ posts: [ShouldIBuyPost]) {
        self.posts = posts
        let isCurrentPostStillThere = posts.contains { $0.id == self.currentPostID }
        if !isCurrentPostStillThere {
            self.currentPostID = posts.first?.id
        }
    }

    /// 글 식별자로 상세 ViewModel을 만들어 상세로 이동한다.
    func showShouldIBuyDetail(postID: ShouldIBuyPost.ID) {
        self.show(.shouldIBuyDetail(self.makeShouldIBuyDetailViewModel(postID)))
    }

    /// 이동한 화면을 닫는다.
    func closeDestination() {
        self.destination = nil
    }

    /// 이동 대상의 닫기 동작을 연결하고 이동한다.
    private func show(_ destination: Destination) {
        switch destination {
        case let .shouldIBuyDetail(viewModel):
            viewModel.onClose = { [weak self] in
                self?.closeDestination()
            }
        }
        self.destination = destination
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: VoteStatus.Choice, postID: ShouldIBuyPost.ID) async {
        guard let post = self.posts.first(where: { $0.id == postID }) else { return }
        try? await self.vote.execute(postID: postID, choice: choice, currentChoice: post.voteStatus.myChoice)
    }

    /// 살까말까 글 작성을 시작한다. 작성 화면이 생기면 연결한다.
    func startWritingPost() {}
}

// MARK: - 이동 대상

extension GroupHomeViewModel {

    /// 그룹 홈에서 push할 수 있는 화면. 이동 상태는 `destination` 하나로만 나타내고, 화면이 늘면 case를 더한다.
    /// 이동 대상이 그 화면의 ViewModel을 들고 있다. 같은 ViewModel 인스턴스끼리만 같은 대상으로 본다.
    public enum Destination: Hashable {

        /// 살까말까 상세와 그 ViewModel.
        case shouldIBuyDetail(ShouldIBuyDetailViewModel)

        /// 같은 case이고 ViewModel 인스턴스가 같으면 같은 대상이다.
        public static func == (lhs: Destination, rhs: Destination) -> Bool {
            switch (lhs, rhs) {
            case let (.shouldIBuyDetail(lhsViewModel), .shouldIBuyDetail(rhsViewModel)):
                lhsViewModel === rhsViewModel
            }
        }

        /// ViewModel 인스턴스를 기준으로 해시한다.
        public func hash(into hasher: inout Hasher) {
            switch self {
            case let .shouldIBuyDetail(viewModel):
                hasher.combine(ObjectIdentifier(viewModel))
            }
        }
    }
}

// MARK: - 페이저 표시 값

extension GroupHomeViewModel {

    /// page control이 가리키는 글 순번(0부터). 찾지 못하면 0.
    var currentPostIndex: Int {
        self.posts.firstIndex { $0.id == self.currentPostID } ?? 0
    }
}
