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

    /// 상품 영역에 보여 줄 내용. 글이 없으면 `nil`.
    private(set) var productContent: ProductContent?

    /// 글 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 글의 식별자.
    private let postID: ShouldIBuyPost.ID

    /// 글 하나를 구독하는 UseCase.
    private let observePost: any ObservePostUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase. 그룹 홈과 같은 규칙이다.
    private let vote: any VoteUseCase

    /// 글 식별자와 UseCase를 받아 만들고, 그 글의 구독을 시작한다. 글이 없을 때의 처리는 지금 단계에서 다루지 않는다.
    public init(postID: ShouldIBuyPost.ID, observePost: any ObservePostUseCase, vote: any VoteUseCase) {
        self.postID = postID
        self.observePost = observePost
        self.vote = vote
        self.bindPost()
    }

    /// 글 구독을 시작한다. 글은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bindPost() {
        self.observePost.execute(postID: self.postID)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] post in
                self?.post = post
                self?.updateProductContent(post?.voteType)
            }
            .store(in: &self.cancellables)
    }

    /// 받은 글의 상품으로 내용을 다시 만든다. 보고 있던 A/B는 유지한다.
    private func updateProductContent(_ voteType: ShouldIBuyPost.VoteType?) {
        switch voteType {
        case let .single(product):
            self.productContent = .single(product)
        case let .choice(optionA, optionB):
            var viewingOption = VoteStatus.Choice.first
            if case let .choice(_, _, current) = self.productContent {
                viewingOption = current
            }
            self.productContent = .choice(optionA: optionA, optionB: optionB, viewingOption: viewingOption)
        case nil:
            self.productContent = nil
        }
    }

    /// A/B 중 화면에 보여 줄 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func selectViewingOption(_ option: VoteStatus.Choice) {
        guard case let .choice(optionA, optionB, _) = self.productContent else { return }
        self.productContent = .choice(optionA: optionA, optionB: optionB, viewingOption: option)
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 글의 내 투표를 넘긴다.
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: VoteStatus.Choice) async {
        guard let post = self.post else { return }
        try? await self.vote.execute(postID: self.postID, choice: choice, currentChoice: post.voteStatus.myChoice)
    }

    /// 상품 링크를 연다. 링크로 이동하는 화면이 생기면 연결한다.
    func openProductLink(_ url: URL) {}

    /// 댓글을 보여 준다. 댓글 화면이 생기면 연결한다.
    func showComments() {}
}

// MARK: - ShouldIBuyDetailViewModel.ProductContent

extension ShouldIBuyDetailViewModel {

    /// 상품 영역의 내용.
    enum ProductContent {

        /// 단품.
        case single(ShouldIBuyPost.Product)

        /// A/B와 화면에 보여 주는 쪽.
        case choice(optionA: ShouldIBuyPost.Product, optionB: ShouldIBuyPost.Product, viewingOption: VoteStatus.Choice)
    }
}
