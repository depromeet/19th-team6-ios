import TransactionDomain

// MARK: - CategoryCreateRequest

/// `POST /api/v1/categories`의 바디.
struct CategoryCreateRequest: Encodable, Sendable {

    /// 지출용인지 수입용인지. 추가한 뒤에는 바꿀 수 없다.
    let type: TransactionTypeDTO

    /// 화면에 보일 이름. 서버는 20자까지 받는다.
    let name: String

    /// 아이콘 키. 예: `"food"`.
    let iconKey: String

    /// 도메인 값으로 바디를 만든다.
    init(_ category: TransactionCategorySubmission) {
        self.type = TransactionTypeDTO(category.type)
        self.name = category.name
        self.iconKey = category.iconKey
    }
}

// MARK: - CategoryUpdateRequest

/// `PATCH /api/v1/categories/{id}`의 바디.
struct CategoryUpdateRequest: Encodable, Sendable {

    /// 새 이름. 서버는 20자까지 받는다.
    let name: String

    /// 새 아이콘 키. 예: `"food"`.
    let iconKey: String

    /// 도메인 값으로 바디를 만든다.
    init(_ category: TransactionCategory) {
        self.name = category.name
        self.iconKey = category.iconKey
    }
}
