import TransactionDomain

// MARK: - TransactionTypeDTO

/// 서버가 내역의 종류를 나타내는 값. 응답을 읽을 때와 요청을 보낼 때 같이 쓴다.
enum TransactionTypeDTO: String, Codable, Sendable {

    /// 지출.
    case expense = "EXPENSE"

    /// 수입.
    case income = "INCOME"
}

// MARK: - 도메인 변환

extension TransactionTypeDTO {

    /// 도메인의 내역 종류를 서버 값으로 바꾼다.
    init(_ type: TransactionType) {
        switch type {
        case .expense: self = .expense
        case .income: self = .income
        }
    }

    /// 도메인의 내역 종류로 바꾼다.
    func toDomain() -> TransactionType {
        switch self {
        case .expense: .expense
        case .income: .income
        }
    }
}
