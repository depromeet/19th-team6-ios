import Foundation

// MARK: - AmountFormat

/// 화면에 보여 줄 금액 문자열을 만든다.
public enum AmountFormat {

    /// 쉼표를 넣은 숫자. 예: `16000` → `16,000`.
    public static func number(_ amount: Int) -> String {
        amount.formatted()
    }

    /// 지출 금액. 0이면 부호 없이 `0`, 아니면 `-16,000`.
    public static func expense(_ amount: Int) -> String {
        amount == 0 ? "0" : "-\(self.number(amount))"
    }

    /// 좁은 자리에 넣을 수입 금액. 만 원 이상은 만 단위로 줄여 소수 첫째 자리까지 버림한다. 예: `300000` → `+30만`, `2596000` → `+259.6만`.
    public static func compactIncome(_ amount: Int) -> String {
        guard amount >= 10000 else {
            return "+\(self.number(amount))"
        }

        let tenThousands = Double(amount) / 10000
        let rounded = (tenThousands * 10).rounded(.down) / 10
        let text = rounded == rounded.rounded() ? String(Int(rounded)) : String(rounded)

        return "+\(text)만"
    }
}
