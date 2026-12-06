// MARK: - TransactionCategoryRepository

/// 카테고리 목록을 읽고 쓰는 규약. 구현은 TransactionDataProvider 모듈에 둔다.
public protocol TransactionCategoryRepository: Sendable {

    /// 기본 카테고리와 사용자가 추가한 카테고리를 모두 가져온다.
    func fetchCategories() async throws -> [TransactionCategory]

    /// 사용자가 만든 카테고리를 추가한다.
    func add(_ category: TransactionCategory) async throws

    /// 사용자가 만든 카테고리를 지운다. 그 카테고리의 내역은 같은 종류(지출·수입)의 기타 카테고리로 옮겨진다.
    func delete(id: TransactionCategory.ID) async throws
}
