import Foundation

// MARK: - VoteSubmission

/// 작성자가 등록을 확정한 단일 상품 투표다.
public struct VoteSubmission: Sendable {

    /// 작성자가 등록한 질문이다.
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
    /// 등록할 그룹의 식별자와 커뮤니티 공개 여부를 담는다.
    public let audience: VoteAudience
    /// 서버가 등록 시각을 기준으로 적용할 투표 기간이다.
    public let duration: VoteDuration

    /// 입력을 마친 상품과 공개 설정을 묶는다.
    public init?(
        title: String,
        content: String,
        photos: [Data],
        productName: String? = nil,
        price: Int,
        link: URL?,
        audience: VoteAudience,
        duration: VoteDuration
    ) {
        guard Self.isValid(title: title, content: content, price: price, audience: audience) else {
            return nil
        }

        self.title = title
        self.content = content
        self.photos = photos
        self.productName = productName
        self.price = price
        self.link = link
        self.audience = audience
        self.duration = duration
    }

    /// 등록 가능한 질문인지 검사한다.
    public static func isValid(title: String, content: String, price: Int, audience: VoteAudience) -> Bool {
        title.contains { !$0.isWhitespace } && content.contains { !$0.isWhitespace }
            && price > 0 && audience.isValid
    }
}
