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
            audience: VoteAudience(ids: ["1"]),
            duration: .halfDay
        ))
        var attempts = 0
        do {
            _ = try await VoteCreateRequest(submission) { _ in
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
                                                     audience: VoteAudience(ids: ["demo"]), duration: .week))
        do {
            _ = try await VoteCreateRequest(submission) { _ in
                Issue.record("그룹 검증 전에 업로드 시작")
                return []
            }
            Issue.record("잘못된 그룹으로 요청이 만들어짐")
        } catch VoteCreationError.membershipChanged {}
    }

    @Test func singleWithoutPhotos() async throws {
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(ids: ["12", "3"]), duration: .oneDay))
        let request = try await VoteCreateRequest(submission) { _ in
            Issue.record("사진이 없으면 업로드하지 않아야 한다")
            return []
        }
        #expect(request.groupIds == [3, 12])
        #expect(request.type == "BUY_OR_NOT")
        #expect(request.duration == "H24")
        #expect(request.products.count == 1)
        #expect(request.products.first?.imageUrls == [])
    }

    @Test func comparisonPreservesOrder() async throws {
        let a = try #require(VoteSubmission.Product(photos: [Data([1]), Data([2])], name: "A", price: 1, link: nil))
        let b = try #require(VoteSubmission.Product(photos: [Data([3])], name: "B", price: 2, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .comparison(a: a, b: b),
                                                     audience: VoteAudience(ids: ["1"]), duration: .threeDays))
        let request = try await VoteCreateRequest(submission) { photos in
            try photos.map { data in try #require(URL(string: "https://example.com/" + String(data[0]))) }
        }
        #expect(request.type == "CHOICE")
        #expect(request.duration == "THREE_DAYS")
        #expect(request.products.map { $0.name } == ["A", "B"])
        #expect(request.products.map { $0.imageUrls.map { $0.lastPathComponent } } == [["1", "2"], ["3"]])
    }

    @Test func mapsServerIdentifiersAndDeadline() throws {
        let json = """
        {"shouldIBuy":{"id":42,"type":"BUY_OR_NOT","title":"질문","isMine":true,"commentCount":0,"author":{"memberId":7},"closesAt":"2026-12-27T12:00:00",
        "products":[{"id":11,"price":100,"imageUrls":[]}]}}
        """
        let response = try JSONDecoder().decode(CreatedVoteResponse.self, from: Data(json.utf8))
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        let submission = try #require(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                                                     audience: VoteAudience(ids: ["1"]), duration: .sixHours))
        let post = try response.post(for: submission)
        #expect(post.id == "42")
        #expect(post.authorID == "7")
        let expected = try Date("2026-12-27T03:00:00Z", strategy: .iso8601)
        #expect(post.vote.closesAt == expected)
    }

    @Test func rejectsInvalidProductsAndAudience() throws {
        #expect(VoteSubmission.Product(photos: [], name: nil, price: 100_000_000, link: nil) == nil)
        #expect(VoteSubmission
            .Product(photos: Array(repeating: Data([1]), count: 4), name: nil, price: 1, link: nil) == nil)
        let item = try #require(VoteSubmission.Product(photos: [], name: nil, price: 100, link: nil))
        #expect(VoteSubmission(title: "질문", content: "본문", products: .single(item),
                               audience: VoteAudience(community: true), duration: .week) == nil)
    }

    @Test func refreshAfterCreationKeepsGroupAndDeduplicatesMine() async throws {
        let samples = InMemoryShouldIBuyRepository.sampleSummaries
        let group = samples[0]
        let post = samples[1].shouldIBuy
        let confirmed = ShouldIBuySummary(shouldIBuy: post, isMine: true, myChoice: nil, commentCount: 4)
        let feed = InMemoryShouldIBuyRepository(currentUserID: "me", summaries: [group]) {
            [confirmed, confirmed]
        }
        await feed.insert(post)
        await feed.refreshTask?.value
        let result = await feed.summaries
        #expect(result.filter { $0.isMine } == [confirmed])
        #expect(result.filter { !$0.isMine } == [group])
    }

    @Test(arguments: [true, false])
    func pendingPostSurvivesFailedOrDelayedRead(failure: Bool) async throws {
        let post = InMemoryShouldIBuyRepository.sampleSummaries[0].shouldIBuy
        let feed = InMemoryShouldIBuyRepository(currentUserID: "me", summaries: []) {
            if failure { throw URLError(.notConnectedToInternet) }
            return []
        }
        await feed.insert(post)
        await feed.refreshTask?.value
        let result = await feed.summaries
        #expect(result.count == 1)
        #expect(result.first?.isMine == true)
        #expect(result.first?.shouldIBuy.id == post.id)
    }

    @Test func mineResponseMapsComparisonVotes() throws {
        let json = """
        {"items":[{"id":42,"author":{"memberId":7},"closesAt":"2026-12-27T12:00:00",
        "type":"CHOICE","title":"비교","isMine":true,"commentCount":3,
        "products":[{"id":11,"price":100,"imageUrls":[],"voteCount":2},
        {"id":12,"price":200,"imageUrls":[],"voteCount":4}]}]}
        """
        let list = try JSONDecoder().decode(ShouldIBuyListResponse.self, from: Data(json.utf8))
        let items = try list.toDomain()
        let item = try #require(items.first)
        #expect(item.isMine)
        #expect(item.shouldIBuy.vote.count(for: .product("12")) == 4)
        #expect(item.commentCount == 3)
        #expect(ShouldIBuyAPI.fetchSummaries(scope: .mine).queryItems.first?.value == "MINE")
    }
}
