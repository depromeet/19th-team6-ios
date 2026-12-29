import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - VoteCreatePolicy

/// 작성 화면에서 허용하는 입력 범위다.
enum VoteCreatePolicy {

    static let titleLimit = 30
    static let productNameLimit = 30
    static let priceDigits = 8
    static let linkLimit = 500
    static let photoLimit = 3
    static let contentLimit = 200

    /// 변경되지 않은 앞뒤 문자를 보존하고 새로 입력한 부분만 줄인다.
    static func limited(_ value: String, previous: String, limit: Int) -> String {
        guard value.count > limit else { return value }
        let prefixCount = zip(previous, value).prefix { $0 == $1 }.count
        let tail = previous.dropFirst(prefixCount).reversed()
        let suffixCount = zip(tail, value.reversed()).prefix { $0 == $1 }.count
        return String(value.prefix(limit - suffixCount)) + value.suffix(suffixCount)
    }
}

// MARK: - ProductDraft

/// 사진과 상품명, 가격, 입력 중인 링크를 함께 보관한다.
@MainActor
@Observable
final class ProductDraft {

    /// 선택한 순서대로 저장한 JPEG 사진이다.
    private(set) var photos: [Data] = []
    var isLoadingPhotos = false
    /// 상품명은 질문과 별도로 입력한다.
    private(set) var name = ""
    /// 아직 입력하지 않았으면 nil이다.
    private(set) var price: Int?
    /// 주소를 붙여넣기 전에는 빈 문자열이다.
    var link = ""

    private static let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)

    /// 생략한 스킴을 채운다. 예를 들어 example.com은 https 주소가 된다.
    var url: URL? { Self.parseLink(self.link) }

    /// 미리보기와 등록에 같은 주소 검증을 적용한다.
    static func parseLink(_ value: String) -> URL? {
        var text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.contains(where: \.isWhitespace) {
            let range = NSRange(text.startIndex..., in: text)
            guard let match = self.detector?.firstMatch(in: text, range: range),
                  let linkRange = Range(match.range, in: text) else { return nil }
            text = String(text[linkRange])
        }
        guard !text.isEmpty, let url = URL(string: text.contains("://") ? text : "https://" + text),
              ["http", "https"].contains(url.scheme?.lowercased() ?? ""), let host = url.host(), host.contains("."),
              !host.hasSuffix("."), url.user == nil, url.password == nil else {
            return nil
        }
        return url.absoluteString.count <= VoteCreatePolicy.linkLimit ? url : nil
    }
}

// MARK: - 입력

extension ProductDraft {

    /// 아직 상품 정보를 입력하지 않았는지 확인한다.
    var isEmpty: Bool {
        self.photos.isEmpty && self.price == nil
            && self.name.allSatisfy(\.isWhitespace) && self.link.allSatisfy(\.isWhitespace)
    }

    func updateName(_ value: String) {
        self.name = VoteCreatePolicy.limited(value, previous: self.name, limit: VoteCreatePolicy.productNameLimit)
    }

    /// 숫자를 모두 지우면 미입력 상태로 돌아간다.
    func updatePrice(_ value: String) {
        let digits = value.filter { !$0.isWhitespace && $0 != "," && $0 != "원" }
        guard digits.allSatisfy({ $0.isASCII && $0.isNumber }) else { return }
        if digits.count <= VoteCreatePolicy.priceDigits { self.price = Int(digits) }
    }

    /// 선택한 순서대로 남은 자리만 채운다.
    func addPhotos(_ photos: [Data]) {
        let remaining = VoteCreatePolicy.photoLimit - self.photos.count
        self.photos.append(contentsOf: photos.prefix(remaining))
    }

    /// 현재 사진 목록에 있는 항목만 삭제한다.
    func removePhoto(at index: Int) {
        guard self.photos.indices.contains(index) else { return }
        self.photos.remove(at: index)
    }
}

// MARK: - 등록

extension ProductDraft {

    /// 선택 입력은 비워 둘 수 있지만 잘못된 주소를 생략하고 등록하지는 않는다.
    func makeProduct() -> VoteSubmission.Product? {
        let url = self.url
        guard !self.isLoadingPhotos, let price = self.price, self.link.isEmpty || url != nil else { return nil }

        let name = self.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return VoteSubmission.Product(
            photos: self.photos,
            name: name.isEmpty ? nil : name,
            price: price,
            link: url
        )
    }
}
