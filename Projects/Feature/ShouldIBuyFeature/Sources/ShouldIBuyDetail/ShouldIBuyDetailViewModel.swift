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

    /// 글 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 글의 식별자.
    private let postID: ShouldIBuyPost.ID

    /// 글 하나를 구독하는 UseCase.
    private let observePostUseCase: any ObservePostUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase. 그룹 홈과 같은 규칙이다.
    private let voteUseCase: any VoteUseCase

    /// 글 식별자와 UseCase를 받아 만들고, 그 글의 구독을 시작한다. 글이 없을 때의 처리는 지금 단계에서 다루지 않는다.
    public init(postID: ShouldIBuyPost.ID, observePostUseCase: any ObservePostUseCase, voteUseCase: any VoteUseCase) {
        self.postID = postID
        self.observePostUseCase = observePostUseCase
        self.voteUseCase = voteUseCase
        self.bindPost()
    }

    /// 글 구독을 시작한다. 글은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bindPost() {
        self.observePostUseCase.execute(postID: self.postID)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] post in
                MainActor.assumeIsolated { self?.post = post }
            }
            .store(in: &self.cancellables)
    }

    /// 투표 버튼(사 / 사지마, A / B)을 눌렀을 때.
    /// 투표인지 취소인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 글의 내 투표를 넘긴다.
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func voteButtonTapped(_ choice: VoteTally.Choice) async {
        guard let post = self.post else { return }
        try? await self.voteUseCase.execute(postID: self.postID, choice: choice, currentChoice: post.tally.myChoice)
    }

    /// 상품 링크 칸을 눌렀을 때. 링크로 이동하는 화면이 생기면 연결한다.
    func linkButtonTapped(_ url: URL) {}

    /// 댓글 버튼을 눌렀을 때. 댓글 화면이 생기면 연결한다.
    func commentButtonTapped() {}
}
