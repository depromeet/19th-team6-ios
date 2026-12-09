import Foundation

// MARK: - ShouldIBuyPost

/// 투표 중인 살까말까 글.
public struct ShouldIBuyPost: Identifiable, Sendable {

    /// 글을 구분하는 식별자.
    public let id: String

    /// 글쓴이.
    public let author: Author

    /// 글이 올라온 그룹의 식별자.
    public let groupID: String

    /// 글이 올라온 그룹 이름.
    public let groupName: String

    /// 댓글 수.
    public let commentCount: Int

    /// 투표 종류.
    public let voteType: VoteType

    /// 글 제목.
    public let title: String

    /// 글 본문.
    public let content: String

    /// 선택지별 득표 수와 내 선택. 투표하거나 취소하면 바뀐다.
    public var voteStatus: VoteStatus

    /// 내가 쓴 글인지.
    public let isMine: Bool

    /// 살까말까 글을 만든다.
    public init(
        id: String,
        author: Author,
        groupID: String,
        groupName: String,
        commentCount: Int,
        voteType: VoteType,
        title: String,
        content: String,
        voteStatus: VoteStatus,
        isMine: Bool = false
    ) {
        self.id = id
        self.author = author
        self.groupID = groupID
        self.groupName = groupName
        self.commentCount = commentCount
        self.voteType = voteType
        self.title = title
        self.content = content
        self.voteStatus = voteStatus
        self.isMine = isMine
    }
}

// MARK: - ShouldIBuyPost.VoteType

public extension ShouldIBuyPost {

    /// 살까말까 투표의 종류.
    enum VoteType: Sendable {

        /// 물건 하나를 살지 말지 묻는 단품 투표.
        case single(Product)

        /// 두 물건 중 하나를 고르는 A/B 투표. 물건마다 이미지와 가격이 따로 있다.
        case choice(optionA: Product, optionB: Product)
    }
}

// MARK: - ShouldIBuyPost.Product

public extension ShouldIBuyPost {

    /// 투표에 올라온 물건 하나.
    struct Product: Sendable {

        /// 상품 이미지 주소. 없으면 기본 이미지를 보여 준다.
        public let imageURL: URL?

        /// 상품 가격(원).
        public let price: Int

        /// 상품 링크. 없으면 `nil`.
        public let link: String?

        /// 물건을 만든다.
        public init(imageURL: URL?, price: Int, link: String? = nil) {
            self.imageURL = imageURL
            self.price = price
            self.link = link
        }
    }
}

// MARK: - ShouldIBuyPost.Author

public extension ShouldIBuyPost {

    /// 살까말까를 올린 사람.
    struct Author: Identifiable, Sendable {

        /// 작성자를 구분하는 식별자.
        public let id: String

        /// 작성자 닉네임.
        public let nickname: String

        /// 작성자 프로필 이미지 주소. 없으면 기본 이미지를 보여 준다.
        public let profileImageURL: URL?

        /// 작성자를 만든다.
        public init(id: String, nickname: String, profileImageURL: URL?) {
            self.id = id
            self.nickname = nickname
            self.profileImageURL = profileImageURL
        }
    }
}
