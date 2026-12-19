import Foundation

// MARK: - VoteSubmission

/// 작성자가 등록을 확정한 단일 상품 투표다.
public struct VoteSubmission: Sendable {

    /// 그룹 홈에 표시할 제목이다.
    public let title: String
    /// 공백과 줄바꿈만으로는 등록할 수 없는 필수 본문이다.
    public let content: String
    /// 대표 사진부터 선택 순서대로 보관한다.
    public let photos: [Data]
    /// 상품명을 생략하면 nil이다.
    public let productName: String?
    /// 원 단위 상품 가격이다.
    public let price: Int
    /// 첨부하지 않으면 nil이다.
    public let link: URL?
    /// 공개할 그룹의 식별자와 표시 이름이다.
    public let groups: [String: String]
    /// 커뮤니티에도 게시할지 나타낸다.
    public let community: Bool
    /// 등록 시점에 계산한 마감 시각이다.
    public let closesAt: Date

    /// 입력을 마친 상품과 공개 설정을 묶는다.
    public init?(
        title: String,
        content: String,
        photos: [Data],
        productName: String? = nil,
        price: Int,
        link: URL?,
        groups: [String: String],
        community: Bool,
        duration: VoteDuration,
        now: Date = Date()
    ) {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = productName?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty, !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              price > 0, !groups.isEmpty || community else {
            return nil
        }

        self.title = title
        self.content = content
        self.photos = photos
        self.productName = name?.isEmpty == true ? nil : name
        self.price = price
        self.link = link
        self.groups = groups
        self.community = community
        self.closesAt = duration.closingDate(from: now)
    }
}
