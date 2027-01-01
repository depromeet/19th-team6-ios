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

    let community: Bool

    init(_ submission: VoteSubmission, products: [Product]) {
        self.groupIds = submission.audience.ids.sorted()
        self.community = submission.audience.community
        self.title = submission.title
        self.content = submission.content
        self.duration = switch submission.duration {
        case .week: "WEEK"
        case .threeDays: "THREE_DAYS"
        case .oneDay: "H24"
        case .halfDay: "H12"
        case .sixHours: "H6"
        }
        self.type = switch submission.products {
        case .single: "BUY_OR_NOT"
        case .comparison: "CHOICE"
        }
        self.products = products
    }
}
