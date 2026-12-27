import Foundation

import ShouldIBuyDomain

struct VoteCreateRequest: Encodable {

    struct Product: Encodable {

        let name: String?
        let price: Int
        let linkUrl: URL?
        let imageUrls: [URL]
    }

    let type: String
    let title: String
    let content: String
    let groupIds: [Int64]
    let duration: String
    let products: [Product]

    init(_ submission: VoteSubmission, upload: ([Data]) async throws -> [URL]) async throws {
        self.groupIds = try submission.audience.ids.map {
            guard let id = Int64($0), id > 0 else { throw VoteCreationError.membershipChanged }
            return id
        }.sorted()
        self.title = submission.title
        self.content = submission.content
        self.duration = switch submission.duration {
        case .week: "WEEK"
        case .threeDays: "THREE_DAYS"
        case .oneDay: "H24"
        case .halfDay: "H12"
        case .sixHours: "H6"
        }
        let items: [VoteSubmission.Product]
        switch submission.products {
        case let .single(item):
            self.type = "BUY_OR_NOT"
            items = [item]
        case let .comparison(a, b):
            self.type = "CHOICE"
            items = [a, b]
        }

        var products: [Product] = []
        for item in items {
            try Task.checkCancellation()
            let urls = item.photos.isEmpty ? [] : try await upload(item.photos)
            products.append(Product(name: item.name, price: item.price, linkUrl: item.link, imageUrls: urls))
        }
        self.products = products
    }
}
