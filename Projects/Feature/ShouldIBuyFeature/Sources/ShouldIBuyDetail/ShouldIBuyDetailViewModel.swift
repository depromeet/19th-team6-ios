import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체의 ViewModel. 글과 댓글의 ViewModel을 만들어 갖는다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 글 영역의 ViewModel.
    let post: ShouldIBuyPostViewModel

    /// 댓글 영역의 ViewModel.
    let comments: ShouldIBuyCommentsViewModel

    /// 화면을 닫는 동작. 화면을 띄운 쪽이 넣는다.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// 첫 조회를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 식별자와 UseCase를 받아 글과 댓글의 ViewModel을 만든다.
    public init(
        id: ShouldIBuy.ID,
        observeSummaryUseCase: any ObserveSummaryUseCase,
        loadSummaryUseCase: any LoadSummaryUseCase,
        voteUseCase: any VoteUseCase,
        fetchCommentsUseCase: any FetchCommentsUseCase,
        postCommentUseCase: any PostCommentUseCase
    ) {
        self.post = ShouldIBuyPostViewModel(
            id: id,
            observeSummaryUseCase: observeSummaryUseCase,
            loadSummaryUseCase: loadSummaryUseCase,
            voteUseCase: voteUseCase
        )
        self.comments = ShouldIBuyCommentsViewModel(
            shouldIBuyID: id,
            fetchCommentsUseCase: fetchCommentsUseCase,
            postCommentUseCase: postCommentUseCase
        )
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 처음 한 번만 글과 댓글을 불러온다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else { return }

        self.didStartLoading = true
        await self.reload()
    }

    /// 글과 댓글을 동시에 불러온다. 한쪽이 실패해도 다른 쪽은 그대로 진행한다.
    func reload() async {
        async let post: Void = self.post.reload()
        async let comments: Void = self.comments.reload()
        _ = await (post, comments)
    }
}

// MARK: - 화면 전환

extension ShouldIBuyDetailViewModel {

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }
}
