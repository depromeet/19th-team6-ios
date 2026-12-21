import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import GroupDomain
import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyCommentsViewModel

/// 살까말까 상세 화면의 댓글 영역(목록, 입력창)의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
final class ShouldIBuyCommentsViewModel {

    /// 살까말까 요약. 받기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// 불러온 댓글. 오래된 순이고, 불러오기 전이면 빈 배열이다.
    private(set) var comments: [ShouldIBuyComment] = []

    /// 댓글 작성자들의 프로필. 사용자 ID로 찾는다. 불러오기 전이거나 가져오지 못했으면 빈 딕셔너리다.
    private(set) var profiles: [UserProfile.ID: UserProfile] = [:]

    /// 댓글 작성자별로 나와 함께 속한 그룹. 불러오기 전이거나 가져오지 못했으면 빈 딕셔너리다.
    private(set) var commonGroups: [UserProfile.ID: [GroupSummary]] = [:]

    /// 입력창에 쓰고 있는 댓글.
    var commentText = ""

    /// 입력창에서 고른 댓글 공개 범위.
    private(set) var commentVisibility: ShouldIBuyComment.Visibility = .everyone

    /// 진행 중인 댓글 조회 작업. 새 조회를 시작하면 취소해서 늦게 온 이전 응답을 버린다.
    @ObservationIgnored private var commentsTask: Task<Void, Never>?

    /// 댓글이 달린 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 댓글 작성자들의 프로필을 가져오는 UseCase.
    private let fetchUserProfiles: any FetchUserProfilesUseCase

    /// 나와 댓글 작성자가 함께 속한 그룹을 가져오는 UseCase.
    private let fetchCommonGroups: any FetchCommonGroupsUseCase

    /// 댓글을 가져오는 UseCase.
    private let fetchComments: any FetchCommentsUseCase

    /// 댓글을 올리는 UseCase.
    private let postComment: any PostCommentUseCase

    /// 식별자와 UseCase를 받아 만든다.
    init(
        id: ShouldIBuy.ID,
        fetchUserProfiles: any FetchUserProfilesUseCase,
        fetchCommonGroups: any FetchCommonGroupsUseCase,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase
    ) {
        self.id = id
        self.fetchUserProfiles = fetchUserProfiles
        self.fetchCommonGroups = fetchCommonGroups
        self.fetchComments = fetchComments
        self.postComment = postComment
    }
}

// MARK: - 불러오기

extension ShouldIBuyCommentsViewModel {

    /// 상세 화면이 받은 살까말까로 바꾼다.
    func update(_ summary: ShouldIBuySummary) {
        self.summary = summary
    }

    /// 댓글과 작성자 정보를 불러온다. 진행 중인 조회가 있으면 취소하고 새로 시작한다.
    func reload() async {
        self.commentsTask?.cancel()
        self.commentsTask = Task {
            await self.fetchAll()
        }
        await self.commentsTask?.value
    }

    /// 댓글과 작성자 정보를 가져온다. 취소되면 화면에 반영하지 않고, 더 새로운 조회가 대신한다.
    private func fetchAll() async {
        // TODO: 서버 도입 후 조회마다 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 빈 값으로 둔다.
        let comments = await (try? self.fetchComments.execute(shouldIBuyID: self.id)) ?? []
        let commenterIDs = Set(comments.map(\.authorID))
        // TODO: 서버 도입 후 프로필, 공통 그룹 실패 처리하기. 지금은 실패하면 닉네임과 그룹 없이 댓글만 보인다.
        async let profilesRequest = try? self.fetchUserProfiles.execute(ids: commenterIDs)
        async let commonGroupsRequest = try? self.fetchCommonGroups.execute(with: commenterIDs)
        let (profiles, commonGroups) = await (profilesRequest, commonGroupsRequest)

        guard !Task.isCancelled else { return }

        self.comments = comments
        self.profiles = Dictionary((profiles ?? []).map { ($0.id, $0) }) { _, latest in latest }
        self.commonGroups = commonGroups ?? [:]
    }
}

// MARK: - 입력창

extension ShouldIBuyCommentsViewModel {

    /// 입력창의 글이 올릴 수 있는 상태인지. 비어 있으면 올릴 수 없다.
    var canSendComment: Bool {
        !self.commentText.isEmpty
    }

    /// 입력창의 공개 범위를 전체 ↔ 멤버로 바꾼다.
    func toggleCommentVisibility() {
        self.commentVisibility = self.commentVisibility == .everyone ? .members : .everyone
    }

    /// 입력창의 글을 입력한 그대로 댓글로 올리고 댓글 목록을 다시 불러온다. 입력창은 바로 비우고, 실패하면 글을 되돌린다.
    func sendComment() async {
        guard self.canSendComment else { return }

        let text = self.commentText
        self.commentText.clear()

        do {
            try await self.postComment.execute(shouldIBuyID: self.id, text: text, visibility: self.commentVisibility)
        } catch {
            // TODO: 서버 도입 후 전송 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 글만 되돌리고, 그사이 새로 입력한 글은 덮어쓴다.
            self.commentText = text
            return
        }

        await self.reload()
    }
}

// MARK: - 댓글 줄

extension ShouldIBuyCommentsViewModel {

    /// 헤더에 보일 댓글 개수. 살까말까를 받기 전이면 `0`이다.
    var commentCount: Int {
        self.summary?.commentCount ?? 0
    }

    /// 불러온 댓글을 글에 맞춰 한 줄씩 만든다. 살까말까를 받기 전이면 빈 배열이다.
    var rows: [ShouldIBuyCommentRow] {
        guard let shouldIBuy = self.summary?.shouldIBuy else { return [] }

        return self.comments.map { self.makeRow($0, shouldIBuy: shouldIBuy) }
    }

    /// 댓글 한 줄을 만든다.
    private func makeRow(_ comment: ShouldIBuyComment, shouldIBuy: ShouldIBuy) -> ShouldIBuyCommentRow {
        let isWriter = comment.authorID == shouldIBuy.authorID
        return ShouldIBuyCommentRow(
            comment: comment,
            author: self.profiles[comment.authorID],
            groupText: GroupNamesFormat.text(names: (self.commonGroups[comment.authorID] ?? []).map(\.name)),
            isWriter: isWriter,
            voteBadge: isWriter ? nil : self.voteBadge(comment.authorVotedChoice, kind: shouldIBuy.vote.kind)
        )
    }

    /// 작성자가 투표한 쪽을 배지로 바꾼다. A/B는 몇 번째 상품인지만 담고, 글자는 화면이 정한다.
    private func voteBadge(_ choice: Vote.Choice?, kind: Vote.Kind) -> ShouldIBuyCommentRow.VoteBadge? {
        switch choice {
        case .buy:
            return .buy
        case .notBuy:
            return .notBuy
        case let .product(productID):
            guard case let .choice(products) = kind else { return nil }
            return products.firstIndex { $0.id == productID }.map { .option(index: $0) }
        case nil:
            return nil
        }
    }
}
