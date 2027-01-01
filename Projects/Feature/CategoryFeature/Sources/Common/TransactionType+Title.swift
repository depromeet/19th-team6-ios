import TransactionDomain

// MARK: - TransactionType + Title

extension TransactionType {

    /// 시트 제목에 쓰는 이름. 예: "지출 카테고리 추가"의 "지출".
    var title: String {
        switch self {
        case .expense: "지출"
        case .income: "수입"
        }
    }
}
