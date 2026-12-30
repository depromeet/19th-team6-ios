import Combine
import Foundation

// MARK: - PendingVoteStore

/// 요청 중인 글마다 사용자가 마지막으로 누른 투표를 기억하는 곳. 요청 중이 아닌 글은 담지 않는다.
/// `VoteUseCase`가 적고, `Observe…UseCase`가 저장소의 글에 얹어 화면에 먼저 보여 준다. App이 하나만 만든다.
public final class PendingVoteStore: Sendable {

    /// 글마다 마지막으로 누른 투표.
    private nonisolated(unsafe) let votes = CurrentValueSubject<[ShouldIBuy.ID: PendingVote], Never>([:])

    /// 저장소의 글과 투표를 바뀐 순서대로 합치는 큐. 동시에 바뀌어도 옛 값이 나중에 나가지 않게 한다.
    private let queue = DispatchQueue(label: "ShouldIBuyDomain.PendingVoteStore")

    /// 요청 중인 투표 없이 시작한다.
    public init() {}

    /// 이 글에 마지막으로 누른 투표. 요청 중이 아니면 `nil`이다. 바꾸면 화면에 바로 보인다. `VoteUseCaseImpl`만 바꾼다.
    subscript(id: ShouldIBuy.ID) -> PendingVote? {
        get { self.votes.value[id] }
        set { self.votes.value[id] = newValue }
    }

    /// 저장소의 글에 마지막으로 누른 투표를 얹어 내보낸다. 결과가 같으면 다시 내보내지 않는다.
    func applyingVotes(
        to summaries: AnyPublisher<[ShouldIBuySummary], Never>
    ) -> AnyPublisher<[ShouldIBuySummary], Never> {
        summaries
            .receive(on: self.queue)
            .combineLatest(self.votes.receive(on: self.queue))
            .map { summaries, votes in
                summaries.map { summary in
                    guard let vote = votes[summary.shouldIBuy.id] else { return summary }

                    return summary.changingMyChoice(to: vote.choice)
                }
            }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
}

// MARK: - PendingVote

/// 요청 중인 글에 사용자가 마지막으로 누른 투표.
struct PendingVote: Equatable {

    /// 누른 뒤의 내 선택. 취소했으면 `nil`이다.
    let choice: Vote.Choice?
}
