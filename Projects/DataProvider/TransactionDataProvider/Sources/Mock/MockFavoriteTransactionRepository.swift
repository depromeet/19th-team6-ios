import Foundation

import TransactionDomain

// MARK: - MockFavoriteTransactionRepository

/// 서버 없이 메모리에 즐겨찾기를 들고 있는 구현. 추가, 수정, 삭제한 내용이 앱을 끄기 전까지 유지된다.
public actor MockFavoriteTransactionRepository {

    /// 지금 들고 있는 즐겨찾기 전체. 먼저 추가한 것이 앞이다.
    private var favorites: [FavoriteTransaction]

    /// 샘플 즐겨찾기를 들고 시작한다.
    public init() {
        self.favorites = Self.sampleFavorites()
    }

    /// 지출 7건과 수입 1건이 있는 샘플 즐겨찾기. `id`는 1부터 차례로 붙인다.
    private static func sampleFavorites() -> [FavoriteTransaction] {
        let samples: [(iconKey: String, content: String, amount: Int)] = [
            ("food", "학식", 5500), ("cafe", "아메리카노", 4500), ("food", "편의점", 3200), ("transport", "버스", 1500),
            ("culture", "넷플릭스", 13500), ("living", "통신비", 45000), ("health", "헬스장", 50000),
            ("allowance", "용돈", 300_000)
        ]

        return samples.enumerated().compactMap { offset, sample in
            MockTransactionCategoryRepository.defaultCategories
                .first { $0.iconKey == sample.iconKey }
                .map {
                    FavoriteTransaction(
                        id: Int64(offset + 1),
                        category: $0,
                        amount: sample.amount,
                        content: sample.content
                    )
                }
        }
    }
}

// MARK: - FavoriteTransactionRepository

extension MockFavoriteTransactionRepository: FavoriteTransactionRepository {

    public func fetchFavorites() async throws -> [FavoriteTransaction] {
        self.favorites
    }

    public func add(_ favorite: FavoriteTransactionSubmission) async throws {
        // 서버처럼 저장할 때 `id`를 붙인다.
        self.favorites.append(FavoriteTransaction(
            id: (self.favorites.map(\.id).max() ?? 0) + 1,
            category: favorite.category,
            amount: favorite.amount,
            content: favorite.content
        ))
    }

    public func update(_ favorite: FavoriteTransaction) async throws {
        guard let index = self.favorites.firstIndex(where: { $0.id == favorite.id }) else {
            return
        }

        self.favorites[index] = favorite
    }

    public func delete(id: FavoriteTransaction.ID) async throws {
        self.favorites.removeAll { $0.id == id }
    }
}
