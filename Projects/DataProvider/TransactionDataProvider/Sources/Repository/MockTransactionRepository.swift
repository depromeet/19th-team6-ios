import Foundation

import TransactionDomain

// MARK: - MockTransactionRepository

/// 서버 없이 메모리에 내역을 들고 있는 구현. 추가·수정·삭제한 내용이 앱을 끄기 전까지 유지된다.
/// 여러 화면에 같은 인스턴스를 넣어야 한 화면에서 바꾼 내용이 다른 화면에도 보인다.
public actor MockTransactionRepository {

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

    /// 시연 시나리오에 맞춘 샘플 내역.
    /// - 지난달 1일부터 어제까지: 일(day)로 고른 조합. 일이 4의 배수면 하루 목표를 넘기고, 나머지는 목표 안이다.
    /// - 오늘: 아메리카노 4,500원 1건.
    /// - 수입: 이번 달 1일 월급 2,596,000원, 지난달 15일 용돈 300,000원.
    private static func sampleTransactions(
        categories: [TransactionCategory] = MockTransactionCategoryRepository.defaultCategories,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [Transaction] {
        let today = calendar.startOfDay(for: now)
        let categoryIDByName = Dictionary(categories.map { ("\($0.type)-\($0.name)", $0.id) }) { first, _ in first }

        guard let thisMonth = calendar.dateInterval(of: .month, for: today),
              let start = calendar.date(byAdding: .month, value: -1, to: thisMonth.start)
        else {
            return []
        }

        var result: [Transaction] = []

        func add(_ category: String, _ content: String, _ amount: Int, on date: Date,
                 type: TransactionType = .expense) {
            guard let categoryID = categoryIDByName["\(type)-\(category)"] else {
                return
            }

            result.append(Transaction(categoryID: categoryID, amount: amount, content: content, date: date))
        }

        var date = start
        while date < today {
            let day = calendar.component(.day, from: date)

            for item in Self.expenses(forDay: day) {
                add(item.category, item.content, item.amount, on: date)
            }

            guard let next = calendar.date(byAdding: .day, value: 1, to: date) else {
                break
            }

            date = next
        }

        add("카페", "아메리카노", 4500, on: today)

        if let allowanceDay = calendar.date(byAdding: .day, value: 14, to: start) {
            add("용돈", "용돈", 300_000, on: allowanceDay, type: .income)
        }

        add("월급", "월급", 2_596_000, on: thisMonth.start, type: .income)

        return result
    }

    /// 일(day)로 고른 하루 지출 조합. 목표 안인 날은 11,000원 이하, 넘긴 날은 20,000원 이상이다.
    private static func expenses(forDay day: Int) -> [(category: String, content: String, amount: Int)] {
        if day % 12 == 4 {
            return [("식비", "점심", 9000), ("교통", "택시", 12800)]
        }

        if day % 12 == 8 {
            return [("문화", "영화", 14000), ("카페", "카페라떼", 5000), ("교통", "지하철", 1550)]
        }

        if day % 12 == 0 {
            return [("건강", "약국", 6500), ("식비", "점심", 9000), ("카페", "아메리카노", 4500)]
        }

        switch day % 8 {
        case 1, 5:
            return [("식비", "학식", 5500), ("교통", "지하철", 1550)]
        case 2, 6:
            return [("카페", "아메리카노", 4500), ("생활", "편의점", 3000)]
        case 3:
            return [("식비", "점심", 9000), ("교통", "지하철", 1550)]
        default:
            return [("카페", "카페라떼", 5000), ("생활", "다이소", 5000)]
        }
    }

    /// `from` 카테고리의 내역을 모두 `to` 카테고리로 옮긴다. 카테고리를 지울 때 쓴다.
    func moveTransactions(from categoryID: TransactionCategory.ID, to newCategoryID: TransactionCategory.ID) {
        for index in self.transactions.indices where self.transactions[index].categoryID == categoryID {
            self.transactions[index].categoryID = newCategoryID
        }
    }
}

// MARK: - TransactionRepository

extension MockTransactionRepository: TransactionRepository {

    public func fetchTransactions(in interval: DateInterval) async throws -> [Transaction] {
        self.transactions.filter { interval.start <= $0.date && $0.date < interval.end }
    }

    public func add(_ transaction: Transaction) async throws {
        self.transactions.append(transaction)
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
