import SwiftUI

import DesignSystem
import TransactionDomain

/// 내역 금액을 보여 줄 때의 부호와 색.
extension TransactionType {

    /// 금액 앞에 붙는 부호. 지출은 `-`, 수입은 `+`.
    var amountSign: String {
        switch self {
        case .expense: "-"
        case .income: "+"
        }
    }

    /// 금액 글자색. 지출은 검정, 수입은 초록.
    var amountColor: Color {
        switch self {
        case .expense: .textIconPrimaryBk
        case .income: .brand600
        }
    }
}
