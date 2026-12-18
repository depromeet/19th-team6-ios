// MARK: - FetchTransactionCategoriesUseCase

/// 고를 수 있는 카테고리 전체를 가져온다.
public protocol FetchTransactionCategoriesUseCase: Sendable {

    /// 기본 카테고리와 사용자가 추가한 카테고리를 지출용, 수입용 구분 없이 모두 가져온다.
    func execute() async throws -> [TransactionCategory]
}

// MARK: - FetchTransactionCategoriesUseCaseImpl

/// 카테고리를 Repository에서 그대로 가져오는 구현.
public struct FetchTransactionCategoriesUseCaseImpl {

    /// 카테고리 목록을 가져오는 곳.
    private let repository: any TransactionCategoryRepository

    /// 구현을 만든다.
    public init(repository: any TransactionCategoryRepository) {
        self.repository = repository
    }
}

// MARK: - FetchTransactionCategoriesUseCase

extension FetchTransactionCategoriesUseCaseImpl: FetchTransactionCategoriesUseCase {

    public func execute() async throws -> [TransactionCategory] {
        try await self.repository.fetchCategories()
    }
}
