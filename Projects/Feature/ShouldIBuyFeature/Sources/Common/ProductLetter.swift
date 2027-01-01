// MARK: - ProductLetter

/// A/B 투표에서 상품을 가리키는 글자. 탭, 댓글의 투표 배지, 투표 마감 선택지가 같은 글자를 쓴다.
enum ProductLetter {

    /// 상품이 몇 번째인지(0부터)에 맞는 글자. 글자가 모자라면 빈 글자다.
    /// 예: `0` → `A` / `1` → `B` / `2` → 빈 글자
    static func text(at index: Int) -> String {
        let letters = ["A", "B"]
        return letters.indices.contains(index) ? letters[index] : ""
    }
}
