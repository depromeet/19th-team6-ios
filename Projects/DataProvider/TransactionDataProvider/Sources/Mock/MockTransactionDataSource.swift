import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - MockTransactionDataSource

/// 서버 없이 메모리에 내역을 들고 있는 구현. 추가·수정·삭제한 내용이 앱을 끄기 전까지 유지된다.
/// 서버의 저장소를 흉내 내느라 내역을 들고 있다. 바뀐 내역을 화면에 알리지는 않는다.
public actor MockTransactionDataSource {

    /// 지금 들고 있는 내역 전체.
    private var transactions: [Transaction]

    /// 샘플 내역을 들고 시작한다.
    public init() {
        self.init(transactions: Self.sampleTransactions())
    }

    /// 처음 들고 있을 내역을 받아 만든다.
    public init(transactions: [Transaction]) {
        self.transactions = transactions
    }

    /// 지난달 1일부터 어제까지 날마다 지출 1~3건, 매달 1일에 월급이 있는 샘플 내역. `id`는 1부터 차례로 붙인다.
    /// `categories`에서 이름으로 카테고리를 찾아 채운다.
    private static func sampleTransactions(
        categories: [TransactionCategory] = MockTransactionCategoryRepository.defaultCategories,
        now: Date = Date()
    ) -> [Transaction] {
        let calendar = Calendar.gregorian
        let today = calendar.startOfDay(for: now)
        let categoryByName = Dictionary(categories.map { ($0.name, $0) }) { first, _ in first }

        guard let thisMonth = calendar.dateInterval(of: .month, for: today),
              let start = calendar.date(byAdding: .month, value: -1, to: thisMonth.start),
              let salary = categoryByName["월급"]
        else {
            return []
        }

        let expenses: [(category: String, content: String, amount: Int)] = [
            ("식비", "학식", 5500), ("카페", "아메리카노", 4500), ("교통", "버스", 1500), ("생활", "편의점", 3200),
            ("식비", "저녁", 12000), ("교통", "택시", 9800), ("문화", "영화", 15000), ("생활", "생필품", 8900)
        ]

        var result: [Transaction] = []
        var date = start
        var index = 0

        while date < today {
            if calendar.component(.day, from: date) == 1 {
                result.append(Transaction(
                    id: Int64(result.count + 1),
                    category: salary,
                    amount: 2_500_000,
                    content: "월급",
                    date: date
                ))
            }

            for _ in 0 ..< (index % 3 + 1) {
                let item = expenses[index % expenses.count]
                index += 1

                guard let category = categoryByName[item.category] else {
                    continue
                }

                result.append(Transaction(
                    id: Int64(result.count + 1),
                    category: category,
                    amount: item.amount,
                    content: item.content,
                    date: date
                ))
            }

            guard let next = calendar.date(byAdding: .day, value: 1, to: date) else {
                break
            }

            date = next
        }

        return result
    }

    /// `categoryID` 카테고리의 내역을 모두 `newCategory`로 옮긴다. 카테고리를 지울 때 쓴다.
    func moveTransactions(from categoryID: TransactionCategory.ID, to newCategory: TransactionCategory) {
        self.transactions = self.transactions.map { transaction in
            guard transaction.category.id == categoryID else {
                return transaction
            }

            return Transaction(
                id: transaction.id,
                category: newCategory,
                amount: transaction.amount,
                content: transaction.content,
                date: transaction.date
            )
        }
    }
}

// MARK: - TransactionDataSource

extension MockTransactionDataSource: TransactionDataSource {

    public func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction] {
        self.transactions.filter {
            let components = Calendar.gregorian.dateComponents([.year, .month], from: $0.date)
            return components.year == year && components.month == month
        }
    }

    public func add(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws -> [Transaction] {
        // 서버처럼 저장할 때 `id`를 붙인다.
        let firstID = (self.transactions.map(\.id).max() ?? 0) + 1
        let added = transactions.enumerated().map { offset, transaction in
            Transaction(
                id: firstID + Int64(offset),
                category: transaction.category,
                amount: transaction.amount,
                content: transaction.content,
                date: transaction.date
            )
        }
        self.transactions += added

        return added
    }

    public func update(_ transaction: Transaction) async throws {
        guard let index = self.transactions.firstIndex(where: { $0.id == transaction.id }) else {
            return
        }

        self.transactions[index] = transaction
    }

    public func delete(id: Transaction.ID) async throws {
        self.transactions.removeAll { $0.id == id }
    }
}
