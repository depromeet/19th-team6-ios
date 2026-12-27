import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentsViewModel

/// 살까말까 상세의 댓글 영역 ViewModel.
@MainActor
@Observable
final class ShouldIBuyCommentsViewModel {

    /// 댓글 목록. 오래된 순이고, 불러오기 전이면 `nil`이다.
    private(set) var comments: [ShouldIBuyComment]?

    /// 댓글이 달린 살까말까의 식별자.
    private let shouldIBuyID: ShouldIBuy.ID

    /// 댓글을 가져오는 UseCase.
    private let fetchCommentsUseCase: any FetchCommentsUseCase

    /// 살까말까의 식별자와 UseCase를 받아 만든다.
    init(shouldIBuyID: ShouldIBuy.ID, fetchCommentsUseCase: any FetchCommentsUseCase) {
        self.shouldIBuyID = shouldIBuyID
        self.fetchCommentsUseCase = fetchCommentsUseCase
    }
}

// MARK: - 불러오기

extension ShouldIBuyCommentsViewModel {

    /// 댓글을 불러온다. 실패하면 보던 댓글을 그대로 둔다.
    func reload() async {
        // TODO: 화면 상태와 에러 처리 PR에서 조회 실패를 처리한다.
        guard let comments = try? await self.fetchCommentsUseCase.execute(shouldIBuyID: self.shouldIBuyID) else {
            return
        }

        self.comments = comments
    }
}

// MARK: - 표시 값

extension ShouldIBuyCommentsViewModel {

    /// 대댓글을 포함한 댓글 수. 불러오기 전이면 `nil`이다.
    var commentCount: Int? {
        self.comments?.reduce(0) { $0 + 1 + $1.replies.count }
    }
}
