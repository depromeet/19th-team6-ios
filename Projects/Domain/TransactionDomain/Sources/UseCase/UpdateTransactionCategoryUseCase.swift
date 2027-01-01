// MARK: - UpdateTransactionCategoryUseCase

/// 사용자가 추가한 카테고리의 이름과 아이콘을 고친다.
public protocol UpdateTransactionCategoryUseCase: Sendable {

    /// 같은 `id`의 카테고리를 `category`로 바꾼다. 받아 둔 내역도 새 이름과 아이콘으로 바뀐다.
    func execute(_ category: TransactionCategory) async throws
}

// MARK: - UpdateTransactionCategoryUseCaseImpl

/// 카테고리를 고친 뒤, 받아 둔 내역을 다시 받게 하는 구현.
public struct UpdateTransactionCategoryUseCaseImpl {

    /// 카테고리를 저장하는 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 카테고리를 담은 내역을 들고 있는 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(
        categoryRepository: any TransactionCategoryRepository,
        transactionRepository: any TransactionRepository
    ) {
        self.categoryRepository = categoryRepository
        self.transactionRepository = transactionRepository
    }
}

// MARK: - UpdateTransactionCategoryUseCase

extension UpdateTransactionCategoryUseCaseImpl: UpdateTransactionCategoryUseCase {

    public func execute(_ category: TransactionCategory) async throws {
        try await self.categoryRepository.update(category)

        // 카테고리는 이미 바뀌었으므로, 내역을 다시 받지 못해도 실패로 알리지 않는다.
        try? await self.transactionRepository.reloadLoadedMonths()
    }
}
