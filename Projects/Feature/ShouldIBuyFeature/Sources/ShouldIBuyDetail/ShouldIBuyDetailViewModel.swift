import Combine
import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 구독으로 받은 글. 목록에 글이 없으면 `nil`.
    private(set) var post: ShouldIBuyPost?

    /// A/B에서 지금 보는 쪽. A/B가 아니면 `nil`.
    private(set) var currentOption: VoteStatus.Choice?

    /// 화면을 닫는 동작.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// Combine 구독.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 글의 식별자.
    private let postID: ShouldIBuyPost.ID

    /// 글 하나를 구독하는 UseCase.
    private let observePost: any ObservePostUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 글 식별자와 UseCase를 받아 만들고, 그 글의 구독을 시작한다. 글이 없을 때의 처리는 지금 단계에서 다루지 않는다.
    public init(postID: ShouldIBuyPost.ID, observePost: any ObservePostUseCase, vote: any VoteUseCase) {
        self.postID = postID
        self.observePost = observePost
        self.vote = vote
        self.bindPost()
    }

    // TODO: 서버 연동 시 글 하나 요청 추가. 지금은 메모리 저장소라 구독만으로 받는다.

    /// 글 구독을 시작한다.
    private func bindPost() {
        self.observePost.execute(postID: self.postID)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] post in
                self?.updatePost(post)
            }
            .store(in: &self.cancellables)
    }

    /// 받은 글을 반영한다. A/B면 보던 쪽을 유지하고, 처음이면 A를 본다.
    private func updatePost(_ post: ShouldIBuyPost?) {
        self.post = post
        if case .choice = post?.voteType {
            self.currentOption = self.currentOption ?? .first
        }
    }

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func changeCurrentOption(_ option: VoteStatus.Choice) {
        guard self.currentOption != nil else { return }
        self.currentOption = option
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 글의 내 투표를 넘긴다.
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: VoteStatus.Choice) async {
        guard let post = self.post else { return }
        try? await self.vote.execute(postID: self.postID, choice: choice, currentChoice: post.voteStatus.myChoice)
    }

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }

    /// 상품 링크를 연다. 링크로 이동하는 화면이 생기면 연결한다.
    func openProductLink(_ url: URL) {}

    /// 댓글을 보여 준다. 댓글 화면이 생기면 연결한다.
    func showComments() {}
}
