import Foundation

import TransactionDomain

// MARK: - MockTransactionCategoryRepository

/// 서버 없이 메모리에 카테고리 목록을 들고 있는 구현. 처음엔 기본 카테고리만 있다.
/// 카테고리를 지우면 서버가 할 일을 흉내 내 그 내역을 같은 종류의 기타로 옮긴다.
public actor MockTransactionCategoryRepository {

    /// 지운 지출 카테고리의 내역이 옮겨 가는 곳.
    static let expenseEtc = TransactionCategory(id: 8, name: "기타", iconKey: "cat_etc", type: .expense, isCustom: false)

    /// 지운 수입 카테고리의 내역이 옮겨 가는 곳.
    static let incomeEtc = TransactionCategory(id: 13, name: "기타", iconKey: "cat_etc", type: .income, isCustom: false)

    /// 기본 카테고리. `id`는 서버의 기본 카테고리와 같다. 샘플 내역도 이 카테고리들을 가리킨다.
    /// `iconKey`는 DesignSystem `CategoryIcon`의 값과 같다.
    static let defaultCategories: [TransactionCategory] = [
        TransactionCategory(id: 1, name: "식비", iconKey: "cat_food", type: .expense, isCustom: false),
        TransactionCategory(id: 2, name: "카페", iconKey: "cat_cafe", type: .expense, isCustom: false),
        TransactionCategory(id: 3, name: "쇼핑", iconKey: "cat_shopping", type: .expense, isCustom: false),
        TransactionCategory(id: 4, name: "교통", iconKey: "cat_transport", type: .expense, isCustom: false),
        TransactionCategory(id: 5, name: "생활", iconKey: "cat_living", type: .expense, isCustom: false),
        TransactionCategory(id: 6, name: "문화", iconKey: "cat_culture", type: .expense, isCustom: false),
        TransactionCategory(id: 7, name: "건강", iconKey: "cat_health", type: .expense, isCustom: false),
        expenseEtc,
        TransactionCategory(id: 9, name: "월급", iconKey: "cat_salary", type: .income, isCustom: false),
        TransactionCategory(id: 10, name: "용돈", iconKey: "cat_allowance", type: .income, isCustom: false),
        TransactionCategory(id: 11, name: "부수입", iconKey: "cat_side_income", type: .income, isCustom: false),
        TransactionCategory(id: 12, name: "환급", iconKey: "cat_refund", type: .income, isCustom: false),
        incomeEtc
    ]

    /// 지금 들고 있는 카테고리 전체.
    private var categories: [TransactionCategory]

    /// 카테고리를 지울 때 그 내역을 옮길 내역 저장소. 앱이 다른 화면에 넣는 것과 같은 인스턴스여야 한다.
    private let transactionRepository: MockTransactionRepository

    /// 기본 카테고리를 들고 시작한다.
    public init(transactionRepository: MockTransactionRepository) {
        self.init(categories: Self.defaultCategories, transactionRepository: transactionRepository)
    }

    /// 처음 들고 있을 카테고리를 받아 만든다.
    public init(categories: [TransactionCategory], transactionRepository: MockTransactionRepository) {
        self.categories = categories
        self.transactionRepository = transactionRepository
    }
}

// MARK: - TransactionCategoryRepository

extension MockTransactionCategoryRepository: TransactionCategoryRepository {

    public func fetchCategories() async throws -> [TransactionCategory] {
        self.categories
    }

    public func add(_ category: TransactionCategory) async throws {
        self.categories.append(category)
    }

    public func delete(id: TransactionCategory.ID) async throws {
        guard let category = self.categories.first(where: { $0.id == id }), category.isCustom else {
            return
        }

        let etc = switch category.type {
        case .expense: Self.expenseEtc
        case .income: Self.incomeEtc
        }

        await self.transactionRepository.moveTransactions(from: id, to: etc.id)
        self.categories.removeAll { $0.id == id }
    }
}
