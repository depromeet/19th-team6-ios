import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책 규약.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지를 투표, 취소, 바꿔 투표 중 하나로 반영한다.
    /// - Parameters:
    ///   - id: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 누를 때 화면에 보이던 내 선택. 투표 전이면 `nil`.
    /// 결과는 돌려주지 않는다. 바뀐 글은 서버 응답 전에 구독으로 먼저 온다.
    /// 실패하면 서버가 마지막으로 받아 준 글이 구독으로 다시 오고, 오류를 던진다.
    /// 같은 글의 투표를 보내는 중에 다시 부르면 선택만 바꾸고 바로 끝난다. 그 뒤의 실패는 먼저 부른 쪽이 받는다.
    func execute(id: ShouldIBuy.ID, choice: Vote.Choice, currentChoice: Vote.Choice?) async throws
}

// MARK: - VoteUseCaseImpl

/// 내 투표를 먼저 보여 주고 서버에 보내는 구현. 요청 중에 또 누르면 화면만 바꾸고, 응답이 온 뒤 마지막 투표만 보낸다.
/// 누른 순서대로 처리하려고 `actor`로 둔다. 홈과 상세가 같은 요청을 보도록 App이 하나만 만든다.
public actor VoteUseCaseImpl {

    /// 살까말까 저장소. 서버가 받아 준 글만 들고 있다.
    private let repository: any ShouldIBuyRepository

    /// 요청 중인 글마다 마지막으로 누른 투표.
    private let pendingVotes: PendingVoteStore

    /// 저장소와, 구독하는 UseCase와 같이 쓰는 `PendingVoteStore`를 받아 만든다.
    public init(repository: any ShouldIBuyRepository, pendingVotes: PendingVoteStore) {
        self.repository = repository
        self.pendingVotes = pendingVotes
    }

    /// 누른 뒤의 내 선택을 마지막 투표로 기록한다. 고른 쪽을 다시 눌렀으면 취소로 기록한다. 화면도 이때 바뀐다.
    private func record(_ choice: Vote.Choice, id: ShouldIBuy.ID, currentChoice: Vote.Choice?) {
        // 요청 중이면 화면이 아직 옛 선택일 수 있어, 마지막으로 누른 투표를 누르기 직전의 선택으로 본다.
        let lastVote = self.pendingVotes[id]
        let previousChoice = lastVote == nil ? currentChoice : lastVote?.choice

        let isCancelling = choice == previousChoice
        let newChoice = isCancelling ? nil : choice
        self.pendingVotes[id] = PendingVote(choice: newChoice)
    }

    /// 마지막으로 누른 투표가 서버에 저장될 때까지 하나씩 보낸다. 기다리는 동안 기록이 바뀌었으면 바뀐 투표를 한 번 더 보낸다.
    /// 끝나면 기록을 지운다. 실패했으면 화면은 저장소에 남아 있는 서버의 값으로 돌아간다.
    private func sendUntilLatest(id: ShouldIBuy.ID) async throws {
        defer { self.pendingVotes[id] = nil }

        var sent: PendingVote?
        while let latest = self.pendingVotes[id], latest != sent {
            try await self.send(latest, id: id)
            sent = latest
        }
    }

    /// 투표를 서버에 보낸다. 고른 쪽이 없으면 취소한다.
    private func send(_ vote: PendingVote, id: ShouldIBuy.ID) async throws {
        if let choice = vote.choice {
            try await self.repository.vote(id: id, choice: choice)
        } else {
            try await self.repository.cancelVote(id: id)
        }
    }
}

// MARK: - VoteUseCase

extension VoteUseCaseImpl: VoteUseCase {

    /// 누른 투표를 기록하고, 이 글의 투표를 보내는 중이 아니면 보내기 시작한다.
    /// 보내는 중이면 기록만 한다. 먼저 보내던 쪽이 응답을 받은 뒤 바뀐 기록을 보고 이어서 보낸다.
    public func execute(
        id: ShouldIBuy.ID,
        choice: Vote.Choice,
        currentChoice: Vote.Choice?
    ) async throws {
        let isRequesting = self.pendingVotes[id] != nil
        self.record(choice, id: id, currentChoice: currentChoice)

        guard !isRequesting else { return }

        try await self.sendUntilLatest(id: id)
    }
}
