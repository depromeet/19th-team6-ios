import Foundation

import Network
import TransactionDomain

// MARK: - RemoteTransactionCategoryRepository

/// 서버 API로 카테고리를 가져오고 저장하는 구현.
public struct RemoteTransactionCategoryRepository: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - TransactionCategoryRepository

extension RemoteTransactionCategoryRepository: TransactionCategoryRepository {

    public func fetchCategories() async throws -> [TransactionCategory] {
        let response: CategoryListResponse = try await self.client.send(CategoryAPI.fetchCategories)

        return response.expense.map { $0.toDomain(type: .expense) } + response.income.map { $0.toDomain(type: .income) }
    }

    public func add(_ category: TransactionCategorySubmission) async throws {
        let endpoint = CategoryAPI.addCategory(CategoryCreateRequest(category))
        let _: CategoryResponse = try await self.client.send(endpoint)
    }

    public func update(_ category: TransactionCategory) async throws {
        let endpoint = CategoryAPI.updateCategory(id: category.id, CategoryUpdateRequest(category))
        let _: CategoryResponse = try await self.client.send(endpoint)
    }

    public func delete(id: TransactionCategory.ID) async throws {
        let _: EmptyResponse = try await self.client.send(CategoryAPI.deleteCategory(id: id))
    }
}
