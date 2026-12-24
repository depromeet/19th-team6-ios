import Foundation

// MARK: - VoteCreatePolicy

/// 작성 화면에서 허용하는 입력 범위다.
enum VoteCreatePolicy {

    static let photoLimit = 3
    static let contentLimit = 200

    /// 한글과 이모지를 분리하지 않고 본문을 최대 200자로 자른다.
    static func limitedContent(_ value: String) -> String {
        String(value.prefix(self.contentLimit))
    }
}

// MARK: - ProductDraft

/// 사진과 상품명, 가격, 입력 중인 링크를 함께 보관한다.
struct ProductDraft {

    /// 선택한 순서대로 저장한 JPEG 사진이다.
    var photos: [Data] = []
    /// 상품명은 질문과 별도로 입력한다.
    var name = ""
    /// 아직 입력하지 않았으면 nil이다.
    var price: Int?
    /// 주소를 붙여넣기 전에는 빈 문자열이다.
    var link = ""

    /// 생략한 스킴을 채운다. 예를 들어 example.com은 https 주소가 된다.
    var url: URL? { Self.parseLink(self.link) }

    /// 미리보기와 등록에 같은 주소 검증을 적용한다.
    static func parseLink(_ value: String) -> URL? {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let url = URL(string: text.contains("://") ? text : "https://" + text),
              ["http", "https"].contains(url.scheme?.lowercased() ?? ""), let host = url.host(), host.contains("."),
              !host.hasSuffix("."), url.user == nil, url.password == nil else {
            return nil
        }
        return url
    }
}
