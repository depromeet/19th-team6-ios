// MARK: - FavoriteTransactionRepository

/// 즐겨찾기를 읽고 쓰는 규약. 구현은 TransactionDataProvider 모듈에 둔다.
public protocol FavoriteTransactionRepository: Sendable {

    /// 즐겨찾기를 모두 가져온다. 지출용과 수입용이 섞여 있다.
    func fetchFavorites() async throws -> [FavoriteTransaction]

    /// 즐겨찾기를 추가한다.
    /// - Parameter favorite: 추가할 즐겨찾기. 저장하면서 붙은 `id`는 다시 가져온 목록에 들어 있다.
    func add(_ favorite: FavoriteTransactionSubmission) async throws

    /// 같은 `id`의 즐겨찾기를 새 값으로 바꾼다.
    func update(_ favorite: FavoriteTransaction) async throws

    /// `id`에 해당하는 즐겨찾기를 지운다. 이 즐겨찾기로 적은 내역은 그대로 남는다.
    func delete(id: FavoriteTransaction.ID) async throws
}
