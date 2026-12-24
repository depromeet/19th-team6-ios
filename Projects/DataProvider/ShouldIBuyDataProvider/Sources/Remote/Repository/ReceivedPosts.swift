import ShouldIBuyDomain

// MARK: - ReceivedPosts

/// 서버에서 받은 살까말까와 홈 목록의 순서. 늦게 도착한 이전 응답이 새 값을 덮지 않게 한다.
///
/// 목록을 받는 사이에 투표하면, 투표하기 전 값이 담긴 목록이 투표 응답보다 늦게 도착할 수 있다.
/// 그래서 조회한 값은, 조회를 보낸 뒤에 반영된 다른 값이 없을 때만 받아들인다.
struct ReceivedPosts: Sendable {

    /// 받은 글. 목록과 상세가 같은 값을 본다. 목록에 없는 글도 상세를 받았으면 담는다.
    private var summaries: [ShouldIBuy.ID: ShouldIBuySummary] = [:]

    /// 홈 목록에 보일 글 ID. 서버가 준 순서다. 목록을 받기 전이면 `nil`이다.
    private var listIDs: [ShouldIBuy.ID]?

    /// 마지막으로 반영한 목록 조회를 보낸 번호.
    private var listNumber = 0

    /// 글마다 이 번호보다 나중에 보낸 조회만 받아들인다.
    private var readNumbers: [ShouldIBuy.ID: Int] = [:]

    /// 글마다 마지막으로 반영한 변경(투표, 취소, 마감)을 보낸 번호.
    private var changeNumbers: [ShouldIBuy.ID: Int] = [:]

    /// 지운 글. 지우기 전에 보낸 조회가 늦게 와도 다시 넣지 않는다.
    private var deletedIDs: Set<ShouldIBuy.ID> = []

    /// 홈 목록. 목록을 받기 전이면 `nil`이다.
    var list: [ShouldIBuySummary]? {
        self.listIDs?.compactMap { self.summaries[$0] }
    }

    /// 받은 글 하나. 받은 적이 없거나 지웠으면 `nil`이다.
    func summary(id: ShouldIBuy.ID) -> ShouldIBuySummary? {
        self.summaries[id]
    }
}

// MARK: - 반영

extension ReceivedPosts {

    /// 조회한 목록으로 바꾼다.
    mutating func applyList(_ list: [ShouldIBuySummary], sentNumber: Int) {
        guard sentNumber > self.listNumber else { return }

        self.listNumber = sentNumber
        self.listIDs = list.map(\.shouldIBuy.id)
        for summary in list {
            self.applyRead(summary, sentNumber: sentNumber)
        }
    }

    /// 조회한 상세로 글 하나를 바꾼다. 홈 목록에 없던 글이면 목록에는 넣지 않는다.
    mutating func applyDetail(_ summary: ShouldIBuySummary, sentNumber: Int) {
        self.applyRead(summary, sentNumber: sentNumber)
    }

    /// 투표, 취소, 마감의 응답으로 글 하나를 바꾼다. 먼저 보낸 변경의 응답이 늦게 오면 버린다.
    /// 반영한 번호를 남겨, 이 변경이 끝나기 전에 보낸 조회가 덮지 못하게 한다.
    mutating func applyChange(_ summary: ShouldIBuySummary, sentNumber: Int, appliedNumber: Int) {
        let id = summary.shouldIBuy.id
        guard !self.deletedIDs.contains(id), sentNumber > self.changeNumbers[id, default: 0] else { return }

        self.changeNumbers[id] = sentNumber
        self.readNumbers[id] = appliedNumber
        self.summaries[id] = summary
    }

    /// 지운 글을 뺀다.
    mutating func remove(id: ShouldIBuy.ID) {
        self.deletedIDs.insert(id)
        self.summaries[id] = nil
    }

    /// 조회한 글 하나를 반영한다. 조회를 보낸 뒤에 반영된 값이 있거나 지운 글이면 버린다.
    private mutating func applyRead(_ summary: ShouldIBuySummary, sentNumber: Int) {
        let id = summary.shouldIBuy.id
        guard !self.deletedIDs.contains(id), sentNumber > self.readNumbers[id, default: 0] else { return }

        self.readNumbers[id] = sentNumber
        self.summaries[id] = summary
    }
}
