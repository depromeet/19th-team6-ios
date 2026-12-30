import Combine
import Foundation
import Testing

import ShouldIBuyDomain
@testable import ShouldIBuyDataProvider

struct VoteCreateRequestTests {

    @Test func uploadFailureStopsCreation() async throws {
        let item = try #require(VoteSubmission.Product(photos: [Data([1])], name: nil, price: 1, link: nil))
        let submission = try #require(VoteSubmission(
            title: "질문",
            content: "본문",
            products: .comparison(a: item, b: item),
            audience: VoteAudience(ids: [1]),
            duration: .halfDay
        ))
        var attempts = 0
        do {
            _ = try await RemoteShouldIBuyDataSource.makeRequest(submission) { _ in
                attempts += 1
                throw URLError(.cannotConnectToHost)
            }
            Issue.record("업로드 실패 후 작성 요청이 만들어짐")
        } catch let error as URLError {
            #expect(error.code == .cannotConnectToHost)
        }
        #expect(attempts == 1)
    }

    @Test func invalidGroupStopsUpload() async throws {
        let item = try #require(VoteSubmission.Product(photos: [Data([1])], name: nil, price: 1, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(ids: [-1]), duration: .week))
        do {
            _ = try await RemoteShouldIBuyDataSource.makeRequest(submission) { _ in
                Issue.record("그룹 검증 전에 업로드 시작")
                return []
            }
            Issue.record("잘못된 그룹으로 요청이 만들어짐")
        } catch VoteCreationError.membershipChanged {}
    }

    @Test func singleWithoutPhotos() async throws {
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(ids: [12, 3]), duration: .oneDay))
        let request = try await RemoteShouldIBuyDataSource.makeRequest(submission) { _ in
            Issue.record("사진이 없으면 업로드하지 않아야 한다")
            return []
        }
        #expect(request.groupIds == [3, 12])
        #expect(request.type == "BUY_OR_NOT")
        #expect(request.duration == "H24")
        #expect(request.products.count == 1)
        #expect(request.products.first?.imageUrls == [])
    }

    @Test func communityOnly() throws {
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(community: true), duration: .oneDay))
        let request = VoteCreateRequest(submission, products: [
            .init(name: nil, price: item.price, linkUrl: nil, imageUrls: [])
        ])
        #expect(request.community)
        #expect(request.groupIds.isEmpty)
    }

    @Test func comparisonPreservesOrder() async throws {
        let a = try #require(VoteSubmission.Product(photos: [Data([1]), Data([2])], name: "A", price: 1, link: nil))
        let b = try #require(VoteSubmission.Product(photos: [Data([3])], name: "B", price: 2, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .comparison(a: a, b: b),
                                                     audience: VoteAudience(ids: [1]), duration: .threeDays))
        let request = try await RemoteShouldIBuyDataSource.makeRequest(submission) { photos in
            try photos.map { data in try #require(URL(string: "https://example.com/" + String(data[0]))) }
        }
        #expect(request.type == "CHOICE")
        #expect(request.duration == "THREE_DAYS")
        #expect(request.products.map { $0.name } == ["A", "B"])
        #expect(request.products.map { $0.imageUrls.map { $0.lastPathComponent } } == [["1", "2"], ["3"]])
    }

    @Test func rejectsInvalidProductsAndAudience() throws {
        #expect(VoteSubmission.Product(photos: [], name: nil, price: 0, link: nil) == nil)
        let url = try #require(URL(string: "HTTPS://example.com"))
        #expect(VoteSubmission.Product(photos: [], name: nil, price: 1, link: url) != nil)
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        #expect(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                               audience: VoteAudience(), duration: .week) == nil)
    }

    private func created() throws -> ShouldIBuySummary {
        let data = Data("""
        {"shouldIBuy":{"id":42,"type":"BUY_OR_NOT","title":"질문","isMine":true,"commentCount":0,
        "author":{"memberId":7,"nickname":"테스트"},"closesAt":"2099-12-27T12:00:00+09:00",
        "buyCount":0,"notBuyCount":0,"products":[{"id":11,"price":100,"voteCount":0,"imageUrls":[]}]}}
        """.utf8)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(ShouldIBuyDetailResponse.self, from: data).toDomain()
    }

    @Test(arguments: [false, true])
    func publishesOnlyAfterFirstLoad(alreadyLoaded: Bool) async throws {
        let source = MockShouldIBuyDataSource(summaries: [])
        let repository = PublishingShouldIBuyRepository(dataSource: source)
        let item = try #require(VoteSubmission.Product(photos: [], name: "상품", price: 100, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(ids: [1]), duration: .week))
        if alreadyLoaded { try await repository.loadSummaries() }
        try await repository.create(submission)
        let expected = try await source.fetchSummaries()
        #expect(expected.count == 1)
        try await confirmation(expectedCount: alreadyLoaded ? 2 : 1) { emitted in
            let subscription = repository.summariesPublisher().sink { posts in
                #expect(posts == expected)
                emitted()
            }
            try await repository.loadSummaries()
            subscription.cancel()
        }
    }

    @Test func mapsServerIdentifiersAndDeadline() throws {
        let post = try self.created().shouldIBuy
        #expect(post.id == 42)
        #expect(post.author.id == 7)
        #expect(post.content == nil)
        let expected = try Date("2099-12-27T03:00:00Z", strategy: .iso8601)
        #expect(post.vote.closesAt == expected)
    }

    @Test(arguments: [true, false])
    func delayedListDoesNotLoseOrDuplicateCreation(confirmed: Bool) throws {
        let post = try self.created()
        var pending: Set<ShouldIBuy.ID> = [42]
        let result = PublishingShouldIBuyRepository.merge(
            confirmed ? [post, post] : [],
            current: [post],
            pending: &pending
        )
        #expect(result == [post])
        #expect(pending.isEmpty == confirmed)
    }
}
