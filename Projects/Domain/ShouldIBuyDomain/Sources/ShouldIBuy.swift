import Foundation

// MARK: - ShouldIBuy

/// 살까말까 투표의 형식 및 입력 데이터입니다.
public struct ShouldIBuy {

    /// 투표 형식의 저장 코드입니다.
    public enum Kind: String {

        /// 상품 하나의 구매 여부를 묻습니다.
        case single

        /// 두 상품 중 하나를 고릅니다.
        case comparison
    }

    /// 투표를 게시할 수 있는 그룹입니다.
    public struct Group {

        /// 그룹의 식별자입니다.
        public let id: String

        /// 그룹에 표시할 이름입니다.
        public let name: String

        /// 그룹 목록에 표시할 멤버 설명입니다.
        public let members: String

        /// 그룹 표시 정보를 만듭니다.
        public init(id: String, name: String, members: String) {
            self.id = id
            self.name = name
            self.members = members
        }
    }

    /// 투표에 첨부하는 상품 정보입니다.
    public struct Item {

        /// 원 단위 가격입니다.
        public var price: Int?

        /// 사용자가 첨부한 상품 링크입니다.
        public var url: URL?

        /// 사용자가 선택한 사진 데이터입니다.
        public var photo: Data?

        /// 가격, 링크, 사진 중 하나라도 입력되었는지 나타냅니다.
        fileprivate var hasInput: Bool {
            self.price != nil || self.url != nil || self.photo != nil
        }

        /// 비어 있는 상품 정보를 만듭니다.
        public init() {}
    }

    /// 등록 시점부터 마감까지 선택할 수 있는 시간입니다.
    public enum Duration: Int {

        /// 일주일 뒤 마감합니다.
        case week = 168

        /// 3일 뒤 마감합니다.
        case threeDays = 72

        /// 24시간 뒤 마감합니다.
        case day = 24

        /// 12시간 뒤 마감합니다.
        case twelveHours = 12

        /// 6시간 뒤 마감합니다.
        case sixHours = 6

        /// 3시간 뒤 마감합니다.
        case threeHours = 3
    }

    /// 고민 내용의 최대 글자 수입니다.
    public static let bodyLimit = 200

    /// 투표 형식입니다.
    public var kind: Kind = .single

    /// 투표 제목입니다.
    public var title = ""

    /// 구매를 고민하는 이유입니다.
    public var body = ""

    /// 단품 투표의 상품입니다.
    public var singleItem = Item()

    /// 비교 투표의 첫 번째 상품입니다.
    public var firstItem = Item()

    /// 비교 투표의 두 번째 상품입니다.
    public var secondItem = Item()

    /// 등록할 그룹의 식별자입니다.
    public var groupIDs: Set<String> = []

    /// 커뮤니티에도 게시할지 나타냅니다.
    public var isCommunitySelected = false

    /// 등록 시점부터 마감까지의 시간(시간 단위)입니다.
    public var duration: Duration?

    /// 유형 전환 시 지워질 입력이 있는지 나타냅니다.
    public var hasInputToDiscard: Bool {
        !self.title.isEmpty || !self.body.isEmpty
            || self.singleItem.hasInput || self.firstItem.hasInput || self.secondItem.hasInput
            || !self.groupIDs.isEmpty || self.isCommunitySelected
    }

    /// 유형을 바꾸고 작성값을 초기화합니다. 선택한 마감시간은 유지합니다.
    public mutating func changeKind(to kind: Kind) {
        guard self.kind != kind else { return }
        let duration = self.duration
        self = Self()
        self.kind = kind
        self.duration = duration
    }

    /// 올리기 버튼을 활성화할 수 있는지 나타냅니다.
    public var canPublish: Bool {
        !self.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && self.body.count <= Self.bodyLimit
            && self.duration != nil
            && (!self.groupIDs.isEmpty || self.isCommunitySelected)
    }

    /// 빈 작성 데이터를 만듭니다.
    public init() {}
}

// MARK: - Sendable

extension ShouldIBuy: Sendable {}

// MARK: - ShouldIBuy.Kind + Codable

extension ShouldIBuy.Kind: Codable {}

// MARK: - ShouldIBuy.Kind + CaseIterable

extension ShouldIBuy.Kind: CaseIterable {}

// MARK: - ShouldIBuy.Kind + Sendable

extension ShouldIBuy.Kind: Sendable {}

// MARK: - ShouldIBuy.Item + Codable

extension ShouldIBuy.Item: Codable {}

// MARK: - ShouldIBuy.Item + Sendable

extension ShouldIBuy.Item: Sendable {}

// MARK: - ShouldIBuy.Group + Identifiable

extension ShouldIBuy.Group: Identifiable {}

// MARK: - ShouldIBuy.Group + Sendable

extension ShouldIBuy.Group: Sendable {}

// MARK: - ShouldIBuy.Duration + CaseIterable

extension ShouldIBuy.Duration: CaseIterable {}

// MARK: - ShouldIBuy.Duration + Sendable

extension ShouldIBuy.Duration: Sendable {}
