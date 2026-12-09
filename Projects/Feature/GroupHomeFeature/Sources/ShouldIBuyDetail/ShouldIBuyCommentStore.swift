import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyComment

/// 살까말까 댓글 한 줄. 시스템 줄(투표 변경)도 같은 타입으로 담는다.
struct ShouldIBuyComment: Identifiable, Sendable {

    /// 줄의 종류.
    enum Kind: Sendable {

        /// 일반 댓글.
        case text(String)

        /// 다른 그룹에서 멤버만 공개로 단 댓글.
        case privateFromOtherGroup

        /// 투표를 바꿨다는 시스템 줄.
        case voteChanged(from: VoteStatus.Choice, to: VoteStatus.Choice)
    }

    /// 식별자.
    let id: String

    /// 쓴 사람 이름. 내 댓글은 "나".
    let authorName: String

    /// 쓴 사람이 투표한 쪽. 투표 전이면 `nil`.
    let choice: VoteStatus.Choice?

    /// 줄의 종류.
    let kind: Kind

    /// 멤버만 공개인지.
    var isMembersOnly = false

    /// 쓴 시각.
    let createdAt: Date

    /// 내가 쓴 줄인지.
    var isMine: Bool { self.authorName == "나" }

    /// 개수에 들어가는 줄인지. 시스템 줄은 세지 않는다.
    var isCountable: Bool {
        if case .voteChanged = self.kind { return false }
        return true
    }
}

// MARK: - ShouldIBuyCommentStore

/// 글마다 댓글을 메모리에 들고 있는 저장소. 앱을 끄면 시드로 돌아간다.
@MainActor
@Observable
final class ShouldIBuyCommentStore {

    /// 글 식별자별 댓글. 아직 열지 않은 글은 없다.
    private var commentsByPostID: [ShouldIBuyPost.ID: [ShouldIBuyComment]] = [:]

    /// 시드 시각의 기준. 앱을 켠 시각.
    @ObservationIgnored private let seedBaseDate = Date()

    /// 이 글의 댓글. 아직 쓴 적이 없으면 글의 댓글 수만큼 시드를 보여 준다. 읽기만 하고 상태는 바꾸지 않는다.
    func comments(for post: ShouldIBuyPost) -> [ShouldIBuyComment] {
        self.commentsByPostID[post.id]
            ?? Self.seed(postID: post.id, count: post.commentCount, now: self.seedBaseDate)
    }

    /// 이 글의 댓글 수. 시스템 줄은 세지 않는다.
    func count(for post: ShouldIBuyPost) -> Int {
        self.comments(for: post).filter(\.isCountable).count
    }

    /// 내 댓글을 맨 아래에 단다.
    func add(text: String, choice: VoteStatus.Choice?, isMembersOnly: Bool, to post: ShouldIBuyPost) {
        var comments = self.comments(for: post)
        comments.append(ShouldIBuyComment(
            id: UUID().uuidString,
            authorName: "나",
            choice: choice,
            kind: .text(text),
            isMembersOnly: isMembersOnly,
            createdAt: Date()
        ))
        self.commentsByPostID[post.id] = comments
    }

    /// 내가 투표를 바꾼 시스템 줄을 단다. 이 글에 내 댓글이 있을 때만 단다.
    func addVoteChange(from: VoteStatus.Choice, to: VoteStatus.Choice, post: ShouldIBuyPost) {
        var comments = self.comments(for: post)
        guard comments.contains(where: \.isMine) else { return }
        comments.append(ShouldIBuyComment(
            id: UUID().uuidString,
            authorName: "나",
            choice: to,
            kind: .voteChanged(from: from, to: to),
            createdAt: Date()
        ))
        self.commentsByPostID[post.id] = comments
    }
}

// MARK: - 시드

private extension ShouldIBuyCommentStore {

    /// 시드 한 줄의 재료. (이름, 투표한 쪽, 종류, 몇 분 전, 멤버만)
    /// 다른 사람의 투표 변경 줄은 시드에 넣지 않는다. 내 투표 변경 줄만 붙는다.
    typealias SeedLine = (String, VoteStatus.Choice, ShouldIBuyComment.Kind, Int, Bool)

    /// 모든 글이 같이 쓰는 댓글 묶음. 앞에서부터 댓글 수만큼 잘라 쓴다. 랜덤 없음.
    static let seedLines: [SeedLine] = [
        ("서연", .second, .text("지금 거 아직 멀쩡하면 좀 더 버텨보는 게 어때"), 60, false),
        ("태훈", .first, .text("필요한 거면 사는 게 맞지"), 30, false),
        ("비공개", .first, .privateFromOtherGroup, 25, true),
        ("채연", .second, .text("다음 달에 더 싸질 수도 있어"), 12, false),
        ("채연", .first, .text("근데 할인 이번 주까지면 사는 게 맞는 듯ㅋㅋ"), 5, false),
        ("윤재", .first, .text("나 이거 써봤는데 진짜 좋아"), 3, false),
    ]

    /// 시연 시나리오 글마다 따로 둔 댓글. 개수는 글의 댓글 수와 같다.
    static let seedLinesByPostID: [ShouldIBuyPost.ID: [SeedLine]] = [
        "post-headphone": [
            ("태훈", .first, .text("통학 길면 노캔 헤드폰은 필수지"), 150, false),
            ("윤재", .second, .text("지금 거 멀쩡하면 좀 더 버텨 봐"), 80, false),
        ],
        "post-headphone-ab": [
            ("서연", .second, .text("B가 노캔이 훨씬 좋대"), 300, false),
        ],
        "post-switch": [
            ("서연", .second, .text("게임기 사면 주말에 밖에 안 나가잖아"), 110, false),
            ("비공개", .first, .privateFromOtherGroup, 90, true),
            ("태훈", .first, .text("당장 사서 나랑 포켓몬 ㄱ"), 60, false),
        ],
    ]

    /// 댓글 수만큼 시드를 만든다. 시스템 줄은 세지 않는다.
    static func seed(postID: ShouldIBuyPost.ID, count: Int, now: Date) -> [ShouldIBuyComment] {
        var result: [ShouldIBuyComment] = []
        var counted = 0
        let lines = self.seedLinesByPostID[postID] ?? self.seedLines
        for (index, line) in lines.enumerated() {
            let comment = ShouldIBuyComment(
                id: "\(postID)-seed-\(index)",
                authorName: line.0,
                choice: line.1,
                kind: line.2,
                isMembersOnly: line.4,
                createdAt: now.addingTimeInterval(-Double(line.3) * 60)
            )
            if comment.isCountable {
                guard counted < count else { break }
                counted += 1
            }
            result.append(comment)
        }
        // 시스템 줄이 끝에 홀로 남으면 뺀다.
        if let last = result.last, !last.isCountable {
            result.removeLast()
        }
        return result
    }
}
