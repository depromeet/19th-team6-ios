// MARK: - DeleteTransactionCategoryUseCase

/// 사용자가 추가한 카테고리를 지운다.
public protocol DeleteTransactionCategoryUseCase: Sendable {

    /// `id`의 카테고리를 지운다. 그 카테고리의 내역은 같은 종류(지출/수입)의 기타로 옮겨지고, 받아 둔 내역에도 반영된다.
    func execute(id: TransactionCategory.ID) async throws
}

// MARK: - DeleteTransactionCategoryUseCaseImpl

/// 카테고리를 지운 뒤, 받아 둔 내역을 다시 받게 하는 구현.
public struct DeleteTransactionCategoryUseCaseImpl {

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

// MARK: - DeleteTransactionCategoryUseCase

extension DeleteTransactionCategoryUseCaseImpl: DeleteTransactionCategoryUseCase {

    public func execute(id: TransactionCategory.ID) async throws {
        try await self.categoryRepository.delete(id: id)

        // 카테고리는 이미 바뀌었으므로, 내역을 다시 받지 못해도 실패로 알리지 않는다.
        try? await self.transactionRepository.reloadLoadedMonths()
    }
}
