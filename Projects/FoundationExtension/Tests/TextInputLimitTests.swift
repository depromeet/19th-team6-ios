import Testing

import FoundationExtension

// MARK: - TextInputLimitTests

/// 최대 글자 수를 넘긴 입력에서 무엇을 남기는지 확인한다.
struct TextInputLimitTests {

    /// 넘지 않으면 입력한 그대로 둔다.
    @Test func withinLimit() {
        #expect(TextInputLimit.apply("가나다", previous: "가나", limit: 3) == "가나다")
    }

    /// 가득 찬 글 앞이나 가운데에 글자를 넣으면 새 글자만 버린다.
    @Test func keepsPreviousCharacters() {
        #expect(TextInputLimit.apply("라가나다", previous: "가나다", limit: 3) == "가나다")
        #expect(TextInputLimit.apply("가라나다", previous: "가나다", limit: 3) == "가나다")
    }

    /// 가득 찬 글의 마지막 받침이 다음 글자로 넘어가는 입력도 받지 않는다.
    @Test func keepsFinalConsonant() {
        #expect(TextInputLimit.apply("가나다나", previous: "가나단", limit: 3) == "가나단")
    }

    /// 자리가 남았으면 들어갈 만큼만 받는다.
    @Test func fillsRemainingSpace() {
        #expect(TextInputLimit.apply("가다라나", previous: "가나", limit: 3) == "가다나")
    }

    /// 이전 값이 이미 최대 글자 수를 넘었어도 어디를 고치든 최대 글자 수에 맞춘다.
    @Test func previousOverLimit() {
        #expect(TextInputLimit.apply("마가나다라", previous: "가나다라", limit: 3) == "나다라")
        #expect(TextInputLimit.apply("가나다라마", previous: "가나다라", limit: 3) == "가나다")
    }

    /// 사용자가 인식하는 글자 단위로 센다.
    @Test func countsCharacters() {
        let emoji = String(repeating: "👨‍👩‍👧", count: 4)
        #expect(TextInputLimit.apply(emoji, previous: "", limit: 3).count == 3)
    }
}
