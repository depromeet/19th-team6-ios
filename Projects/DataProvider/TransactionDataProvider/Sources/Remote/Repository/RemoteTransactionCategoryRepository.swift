import Foundation

import Network
import TransactionDomain

// MARK: - RemoteTransactionCategoryRepository

/// 서버 API로 카테고리 목록을 가져오는 구현.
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

    public func add(_: TransactionCategory) async throws {
        // TODO: 카테고리 추가 화면을 서버에 연결할 때 `POST /api/v1/categories`로 구현한다.
        throw TransactionRemoteError.notImplemented
    }

    public func delete(id _: TransactionCategory.ID) async throws {
        // TODO: 카테고리 삭제를 서버에 연결할 때 `DELETE /api/v1/categories/{id}`로 구현한다.
        throw TransactionRemoteError.notImplemented
    }
}
