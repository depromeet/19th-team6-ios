import Foundation

import TransactionDomain

// MARK: - MockTransactionCategoryRepository

/// 서버 없이 메모리에 카테고리 목록을 들고 있는 구현. 처음엔 기본 카테고리만 있다.
/// 카테고리를 고치거나 지우면 서버가 할 일을 흉내 내 그 카테고리의 내역도 바꾼다.
public actor MockTransactionCategoryRepository {

    /// 지운 지출 카테고리의 내역이 옮겨 가는 곳.
    static let expenseEtc = TransactionCategory(id: 8, name: "기타", iconKey: "etc", type: .expense, isDefault: true)

    /// 지운 수입 카테고리의 내역이 옮겨 가는 곳.
    static let incomeEtc = TransactionCategory(id: 13, name: "기타", iconKey: "etc", type: .income, isDefault: true)

    /// 기본 카테고리. `id`, `name`, `iconKey`는 서버의 기본 카테고리와 같다. 샘플 내역도 이 카테고리들을 가리킨다.
    static let defaultCategories: [TransactionCategory] = [
        TransactionCategory(id: 1, name: "식비", iconKey: "food", type: .expense, isDefault: true),
        TransactionCategory(id: 2, name: "카페", iconKey: "cafe", type: .expense, isDefault: true),
        TransactionCategory(id: 3, name: "쇼핑", iconKey: "shopping", type: .expense, isDefault: true),
        TransactionCategory(id: 4, name: "교통", iconKey: "transport", type: .expense, isDefault: true),
        TransactionCategory(id: 5, name: "생활", iconKey: "living", type: .expense, isDefault: true),
        TransactionCategory(id: 6, name: "문화", iconKey: "culture", type: .expense, isDefault: true),
        TransactionCategory(id: 7, name: "건강", iconKey: "health", type: .expense, isDefault: true),
        expenseEtc,
        TransactionCategory(id: 9, name: "월급", iconKey: "salary", type: .income, isDefault: true),
        TransactionCategory(id: 10, name: "용돈", iconKey: "allowance", type: .income, isDefault: true),
        TransactionCategory(id: 11, name: "부수입", iconKey: "side_income", type: .income, isDefault: true),
        TransactionCategory(id: 12, name: "환급", iconKey: "refund", type: .income, isDefault: true),
        incomeEtc
    ]

    /// 지금 들고 있는 카테고리 전체.
    private var categories = MockTransactionCategoryRepository.defaultCategories

    /// 카테고리를 고치거나 지울 때 그 내역을 바꿀 곳. 내역 Repository에 넣은 것과 같은 인스턴스여야 한다.
    private let transactionDataSource: MockTransactionDataSource

    /// 기본 카테고리를 들고 시작한다.
    public init(transactionDataSource: MockTransactionDataSource) {
        self.transactionDataSource = transactionDataSource
    }

    /// `type`의 기타 카테고리.
    private func etc(of type: TransactionType) -> TransactionCategory {
        switch type {
        case .expense: Self.expenseEtc
        case .income: Self.incomeEtc
        }
    }
}

// MARK: - TransactionCategoryRepository

extension MockTransactionCategoryRepository: TransactionCategoryRepository {

    public func fetchCategories() async throws -> [TransactionCategory] {
        self.categories
    }

    public func add(_ category: TransactionCategorySubmission) async throws {
        // 서버처럼 저장할 때 `id`를 붙이고, 같은 종류의 기타 앞에 놓는다.
        let added = TransactionCategory(
            id: (self.categories.map(\.id).max() ?? 0) + 1,
            name: category.name,
            iconKey: category.iconKey,
            type: category.type,
            isDefault: false
        )
        let etc = self.etc(of: category.type)
        let index = self.categories.firstIndex { $0.id == etc.id } ?? self.categories.endIndex
        self.categories.insert(added, at: index)
    }

    public func update(_ category: TransactionCategory) async throws {
        // 서버처럼 기본 카테고리는 바꾸지 않는다.
        guard let index = self.categories.firstIndex(where: { $0.id == category.id && !$0.isDefault }) else {
            return
        }

        self.categories[index] = category
        await self.transactionDataSource.moveTransactions(from: category.id, to: category)
    }

    public func delete(id: TransactionCategory.ID) async throws {
        // 서버처럼 기본 카테고리는 지우지 않는다.
        guard let category = self.categories.first(where: { $0.id == id && !$0.isDefault }) else {
            return
        }

        await self.transactionDataSource.moveTransactions(from: id, to: self.etc(of: category.type))
        self.categories.removeAll { $0.id == id }
    }
}
