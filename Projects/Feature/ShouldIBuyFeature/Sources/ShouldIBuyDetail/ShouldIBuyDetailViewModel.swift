import Combine
import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체를 대표한다. 글 영역과 댓글 영역의 ViewModel을 들고, 두 영역이 함께 쓰는 살까말까의 구독과 새로고침, 닫기를 맡는다.
/// 글과 댓글의 로직은 각 영역의 ViewModel이 가진다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 글 영역(글쓴이, 상품, 투표)의 ViewModel.
    let post: ShouldIBuyPostViewModel

    /// 댓글 영역(목록, 입력창)의 ViewModel.
    let comments: ShouldIBuyCommentsViewModel

    /// 화면을 닫는 동작.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// 처음 불러오기를 시작했는지. 같은 조회를 다시 보내지 않으려고 둔다.
    @ObservationIgnored private var didStartLoading = false

    /// 살까말까 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummary: any ObserveSummaryUseCase

    /// 살까말까 하나를 다시 받아 오는 UseCase.
    private let refreshSummary: any RefreshSummaryUseCase

    /// 식별자와 UseCase를 받아 글 영역과 댓글 영역의 ViewModel을 만들고, 살까말까 구독을 시작한다.
    public init(
        id: ShouldIBuy.ID,
        observeSummary: any ObserveSummaryUseCase,
        refreshSummary: any RefreshSummaryUseCase,
        vote: any VoteUseCase,
        fetchUserProfile: any FetchUserProfileUseCase,
        fetchUserProfiles: any FetchUserProfilesUseCase,
        fetchCommonGroups: any FetchCommonGroupsUseCase,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase
    ) {
        self.id = id
        self.observeSummary = observeSummary
        self.refreshSummary = refreshSummary
        self.post = ShouldIBuyPostViewModel(
            id: id,
            vote: vote,
            fetchUserProfile: fetchUserProfile
        )
        self.comments = ShouldIBuyCommentsViewModel(
            id: id,
            fetchUserProfiles: fetchUserProfiles,
            fetchCommonGroups: fetchCommonGroups,
            fetchComments: fetchComments,
            postComment: postComment
        )
        self.bind()
    }

    /// 살까말까 구독을 시작한다. 받은 살까말까를 글 영역과 댓글 영역에 넘긴다.
    private func bind() {
        self.observeSummary.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.post.update(summary)
                self?.comments.update(summary)
            }
            .store(in: &self.cancellables)
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 처음 한 번만 불러온다. 같은 요청을 다시 보내지 않는다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else { return }

        self.didStartLoading = true
        await self.reload()
    }

    /// 살까말까와 댓글을 함께 다시 불러온다. 서로 기다리지 않아서 먼저 도착한 쪽이 먼저 보인다.
    func reload() async {
        async let summaryReload: Void = self.reloadSummary()
        async let commentsReload: Void = self.comments.reload()
        _ = await (summaryReload, commentsReload)
    }

    /// 살까말까를 다시 받아 오게 한다. 결과는 구독으로 받는다.
    private func reloadSummary() async {
        // TODO: 서버 도입 후 조회 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 기존 값을 유지한다.
        try? await self.refreshSummary.execute(id: self.id)
    }
}

// MARK: - 화면 정책

extension ShouldIBuyDetailViewModel {

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }
}
