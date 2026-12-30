// MARK: - FetchTransactionCategoriesUseCase

/// 내역에 붙일 수 있는 카테고리를 가져온다.
public protocol FetchTransactionCategoriesUseCase: Sendable {

    /// 기본 카테고리와 사용자가 추가한 카테고리를 모두 가져온다. 지출용과 수입용이 섞여 있다.
    func execute() async throws -> [TransactionCategory]
}

// MARK: - FetchTransactionCategoriesUseCaseImpl

/// Repository에서 카테고리를 가져오는 구현.
public struct FetchTransactionCategoriesUseCaseImpl {

    /// 카테고리를 가져올 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 구현을 만든다.
    public init(categoryRepository: any TransactionCategoryRepository) {
        self.categoryRepository = categoryRepository
    }
}

// MARK: - FetchTransactionCategoriesUseCase

extension FetchTransactionCategoriesUseCaseImpl: FetchTransactionCategoriesUseCase {

    public func execute() async throws -> [TransactionCategory] {
        try await self.categoryRepository.fetchCategories()
    }
}
