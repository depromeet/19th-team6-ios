import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체를 대표한다. 글 영역과 댓글 영역의 ViewModel을 들고, 불러오기 순서와 새로고침, 닫기만 맡는다.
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

    /// 식별자와 UseCase를 받아 글 영역과 댓글 영역의 ViewModel을 만든다.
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
        self.post = ShouldIBuyPostViewModel(
            id: id,
            observeSummary: observeSummary,
            refreshSummary: refreshSummary,
            vote: vote,
            fetchUserProfile: fetchUserProfile
        )
        self.comments = ShouldIBuyCommentsViewModel(
            id: id,
            observeSummary: observeSummary,
            fetchUserProfiles: fetchUserProfiles,
            fetchCommonGroups: fetchCommonGroups,
            fetchComments: fetchComments,
            postComment: postComment
        )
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

    /// 글과 댓글을 함께 다시 불러온다. 서로 기다리지 않아서 먼저 도착한 쪽이 먼저 보인다.
    func reload() async {
        async let postReload: Void = self.post.reload()
        async let commentsReload: Void = self.comments.reload()
        _ = await (postReload, commentsReload)
    }
}

// MARK: - 화면 정책

extension ShouldIBuyDetailViewModel {

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }
}
