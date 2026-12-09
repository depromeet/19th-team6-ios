import Foundation
import Observation

import TransactionDomain

// MARK: - AddTransactionEntry

/// 내역추가 화면에서 입력 중이거나 쌓아 둔 한 줄.
struct AddTransactionEntry: Identifiable, Equatable {

    let id = UUID()

    var category: TransactionCategory?

    var content = ""

    var amount = 0

    /// 내용과 금액이 다 들어갔는지.
    var isComplete: Bool {
        !self.content.trimmingCharacters(in: .whitespaces).isEmpty && self.amount > 0
    }

    /// 지출인지 수입인지. 카테고리를 아직 안 골랐으면 지출.
    var type: TransactionType { self.category?.type ?? .expense }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id && lhs.category?.id == rhs.category?.id && lhs.content == rhs.content && lhs.amount == rhs
            .amount
    }
}

// MARK: - FavoriteTransaction

/// 즐겨찾기 칩 하나.
struct FavoriteTransaction: Identifiable {

    var id: String { "\(self.content)-\(self.amount)" }

    let content: String

    let amount: Int

    let category: TransactionCategory
}

// MARK: - AddTransactionViewModel

/// 내역추가 화면의 상태.
@MainActor
@Observable
public final class AddTransactionViewModel {

    /// 즐겨찾기 시드. 카테고리는 이름과 종류로 찾는다.
    private static let favoriteSeeds: [(content: String, amount: Int, category: String, type: TransactionType)] = [
        ("학식", 5500, "식비", .expense),
        ("아메리카노", 4500, "카페", .expense),
        ("카페라떼", 5000, "카페", .expense),
        ("바닐라라떼", 5500, "카페", .expense),
        ("지하철", 1550, "교통", .expense),
        ("버스", 1500, "교통", .expense),
        ("편의점", 3000, "생활", .expense),
        ("다이소", 5000, "생활", .expense),
        ("월급", 2_596_000, "월급", .income),
        ("알바비", 500_000, "부수입", .income)
    ]

    /// 즐겨찾기 최대 개수.
    static let favoriteLimit = 14

    /// 금액 상한.
    static let maximumAmount = 99_999_999

    /// 고를 수 있는 카테고리 전체.
    private(set) var categories: [TransactionCategory] = []

    /// 즐겨찾기 전체.
    private(set) var favorites: [FavoriteTransaction] = []

    /// 맨 위에서 입력 중인 줄.
    var draft = AddTransactionEntry()

    /// 쌓아 둔 줄. 최근에 쌓은 줄이 앞이다.
    private(set) var entries: [AddTransactionEntry] = []

    /// 저장 중인지. 버튼을 두 번 누르지 못하게 한다.
    private(set) var isSaving = false

    @ObservationIgnored private let transactionRepository: any TransactionRepository

    @ObservationIgnored private let categoryRepository: any TransactionCategoryRepository

    public init(
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository
    ) {
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
    }

    /// 입력한 게 하나라도 있는지. 나가기 확인 팝업을 띄울지 정한다.
    var hasInput: Bool {
        !self.draft.content.isEmpty || self.draft.amount > 0 || !self.entries.isEmpty
    }

    /// 입력 줄을 보고 고른 즐겨찾기. 내용이 들어 있으면 내용이 겹치는 것, 없으면 같은 카테고리, 그것도 없으면 전체.
    var visibleFavorites: [FavoriteTransaction] {
        let keyword = self.draft.content.trimmingCharacters(in: .whitespaces)

        if !keyword.isEmpty {
            let matched = self.favorites.filter { $0.content.contains(keyword) || keyword.contains($0.content) }
            if !matched.isEmpty {
                return matched
            }
        }

        if let category = self.draft.category {
            let matched = self.favorites.filter { $0.category.id == category.id }
            if !matched.isEmpty {
                return matched
            }
        }

        return self.favorites
    }

    /// 입력 줄에 무언가 들어 있어 즐겨찾기를 골라 보여 주는 중인지.
    var isFilteringFavorites: Bool {
        !self.draft.content.isEmpty || self.draft.category != nil
    }

    /// 카테고리를 불러오고 즐겨찾기를 만든다.
    func load() async {
        guard self.categories.isEmpty else {
            return
        }

        let categories = await (try? self.categoryRepository.fetchCategories()) ?? []
        self.categories = categories
        self.favorites = Self.favoriteSeeds.compactMap { seed in
            guard let category = categories.first(where: { $0.name == seed.category && $0.type == seed.type }) else {
                return nil
            }

            return FavoriteTransaction(content: seed.content, amount: seed.amount, category: category)
        }
    }

    /// 입력 줄에 즐겨찾기 내용을 채운다.
    func apply(_ favorite: FavoriteTransaction) {
        self.draft.category = favorite.category
        self.draft.content = favorite.content
        self.draft.amount = favorite.amount
    }

    /// 입력 줄을 쌓고 새 빈 줄을 연다. 카테고리를 안 골랐으면 지출 기타로 넣는다.
    func commitDraft() {
        guard self.draft.isComplete else {
            return
        }

        var entry = self.draft
        entry.content = entry.content.trimmingCharacters(in: .whitespaces)
        if entry.category == nil {
            entry.category = self.categories.first { $0.name == "기타" && $0.type == .expense }
        }

        self.entries.insert(entry, at: 0)
        self.draft = AddTransactionEntry()
    }

    /// 쌓아 둔 줄을 지운다.
    func remove(_ entry: AddTransactionEntry) {
        self.entries.removeAll { $0.id == entry.id }
    }

    /// 쌓아 둔 줄을 오늘 날짜로 저장하고, 저장한 내역의 `id`를 입력한 순서대로 돌려준다.
    func save(now: Date = Date()) async -> [Transaction.ID] {
        guard !self.isSaving else {
            return []
        }

        self.isSaving = true
        defer { self.isSaving = false }

        var savedIDs: [Transaction.ID] = []
        for entry in self.entries.reversed() {
            guard let category = entry.category else {
                continue
            }

            let transaction = Transaction(
                categoryID: category.id,
                amount: entry.amount,
                content: entry.content,
                date: now
            )
            do {
                try await self.transactionRepository.add(transaction)
                savedIDs.append(transaction.id)
            } catch {
                continue
            }
        }

        return savedIDs
    }
}
