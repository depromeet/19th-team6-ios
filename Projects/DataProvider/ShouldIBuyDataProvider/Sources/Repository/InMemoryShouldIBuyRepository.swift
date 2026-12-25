import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyRepository

/// 살까말까 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 목록 하나를 원본으로 두고, 받아 오라는 요청이 오면 목록을 내보낸다.
/// 투표나 취소가 오면 해당 살까말까만 바꿔 다시 내보낸다. 앱을 다시 켜면 처음 넣은 목록으로 돌아간다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
public actor InMemoryShouldIBuyRepository {

    /// 새 글의 작성자로 사용할 현재 사용자 ID.
    private let currentUserID: String

    /// 서버가 들고 있는 것처럼 두는 목록 원본. actor 안에서만 바꾼다.
    private var summaries: [ShouldIBuySummary]

    /// 목록을 구독하는 쪽에 내보내는 통로. 구독하기 전에 내보낸 목록은 받지 못한다.
    private nonisolated(unsafe) let subject = PassthroughSubject<[ShouldIBuySummary], Never>()

    /// 현재 사용자와 초기 목록을 받는다. 목록을 생략하면 샘플로 시작한다.
    public init(currentUserID: String, summaries: [ShouldIBuySummary] = InMemoryShouldIBuyRepository.sampleSummaries) {
        self.currentUserID = currentUserID
        self.summaries = summaries
    }

    /// 내 표를 `transform`이 돌려준 선택지로 옮긴다. 그대로면 내보내지 않고, 없는 살까말까면 오류를 던진다.
    private func updateMyChoice(id: ShouldIBuy.ID, _ transform: (Vote.Choice?) -> Vote.Choice?) throws {
        guard let index = self.summaries.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        let summary = self.summaries[index]
        let newChoice = transform(summary.myChoice)
        guard newChoice != summary.myChoice else { return }

        var shouldIBuy = summary.shouldIBuy
        if let oldChoice = summary.myChoice {
            shouldIBuy.vote.counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            shouldIBuy.vote.counts[newChoice, default: 0] += 1
        }
        self.summaries[index] = ShouldIBuySummary(
            shouldIBuy: shouldIBuy,
            myChoice: newChoice,
            commentCount: summary.commentCount
        )
        self.subject.send(self.summaries)
    }
}

// MARK: - ShouldIBuyRepository

extension InMemoryShouldIBuyRepository: ShouldIBuyRepository {

    /// 작성한 투표를 맨 앞에 넣고 구독자에게 알린다.
    public func create(_ submission: VoteSubmission) async throws {
        let id = UUID().uuidString
        let kind = try self.makeKind(submission.products)
        // 데모에서는 저장소가 서버의 등록 시각과 마감 시각을 정한다.
        let createdAt = Date()
        let closesAt = createdAt.addingTimeInterval(TimeInterval(submission.duration.rawValue) * 3600)
        let post = ShouldIBuy(
            id: id,
            authorID: self.currentUserID,
            audience: submission.audience,
            createdAt: createdAt,
            title: submission.title,
            content: submission.content,
            vote: Vote(kind: kind, counts: [:], closesAt: closesAt, decision: nil)
        )
        self.summaries.insert(ShouldIBuySummary(shouldIBuy: post, myChoice: nil, commentCount: 0), at: 0)
        self.subject.send(self.summaries)
    }

    /// 목록을 구독한다. 받아 오거나 투표로 목록이 바뀔 때 받는다.
    public nonisolated func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.subject.eraseToAnyPublisher()
    }

    /// 들고 있는 목록을 서버에서 받아 온 것처럼 내보낸다.
    public func loadSummaries() async throws {
        self.subject.send(self.summaries)
    }

    /// 투표 전이면 고른 쪽에 표를 더한다.
    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice ?? choice
        }
    }

    /// 이미 투표했으면 내 표를 고른 쪽으로 옮긴다.
    public func changeVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice == nil ? nil : choice
        }
    }

    /// 내 선택이 취소하려는 선택지와 같으면 표를 뺀다.
    public func cancelVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice == choice ? nil : myChoice
        }
    }
}

// MARK: - 상품 저장

private extension InMemoryShouldIBuyRepository {

    /// 두 상품을 모두 저장하기 전에 실패하면 이번 요청에서 만든 사진만 정리한다.
    func makeKind(_ products: VoteSubmission.Products) throws -> Vote.Kind {
        var saved: [URL] = []
        do {
            switch products {
            case let .single(product):
                return try .single(self.saveProduct(product, saved: &saved))
            case let .comparison(a, b):
                let first = try self.saveProduct(a, saved: &saved)
                let second = try self.saveProduct(b, saved: &saved)
                return .choice([first, second])
            }
        } catch {
            for url in saved {
                try? FileManager.default.removeItem(at: url)
            }
            throw error
        }
    }

    /// 상품별 식별자를 파일명에 사용해 서로 다른 상품의 대표 사진을 구분한다.
    func saveProduct(_ product: VoteSubmission.Product, saved: inout [URL]) throws -> Vote.Product {
        let id = UUID().uuidString
        let urls = try product.photos.enumerated().map { index, data in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(id)-\(index).jpg")
            try data.write(to: url, options: .atomic)
            saved.append(url)
            return url
        }
        return Vote.Product(id: id, price: product.price, imageURLs: urls, link: product.link, name: product.name)
    }
}

// MARK: - InMemoryShouldIBuyRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyRepositoryError: Error {

    /// 저장소에 없는 살까말까다.
    case notFound(id: ShouldIBuy.ID)
}
