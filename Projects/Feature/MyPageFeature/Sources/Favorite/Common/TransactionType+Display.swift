import SwiftUI

import DesignSystem
import TransactionDomain

// MARK: - TransactionType + Display

/// 즐겨찾기 금액을 보여 줄 때의 이름, 부호, 색.
extension TransactionType {

    /// 목록의 묶음 제목.
    var title: String {
        switch self {
        case .expense: "지출"
        case .income: "수입"
        }
    }

    /// 입력 칸의 금액 앞에 붙는 부호.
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
        case .income: .brand700
        }
    }
}
