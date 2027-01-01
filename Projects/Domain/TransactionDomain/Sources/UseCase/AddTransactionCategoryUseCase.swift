// MARK: - AddTransactionCategoryUseCase

/// 사용자가 만든 카테고리를 추가한다.
public protocol AddTransactionCategoryUseCase: Sendable {

    /// `category`를 저장한다. 추가한 카테고리는 목록을 다시 가져오면 들어 있다.
    func execute(_ category: TransactionCategorySubmission) async throws
}

// MARK: - AddTransactionCategoryUseCaseImpl

/// Repository에 카테고리를 추가하는 구현.
public struct AddTransactionCategoryUseCaseImpl {

    /// 카테고리를 추가할 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 구현을 만든다.
    public init(categoryRepository: any TransactionCategoryRepository) {
        self.categoryRepository = categoryRepository
    }
}

// MARK: - AddTransactionCategoryUseCase

extension AddTransactionCategoryUseCaseImpl: AddTransactionCategoryUseCase {

    public func execute(_ category: TransactionCategorySubmission) async throws {
        try await self.categoryRepository.add(category)
    }
}
