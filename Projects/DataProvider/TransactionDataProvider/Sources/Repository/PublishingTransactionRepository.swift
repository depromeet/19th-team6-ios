import Combine
import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - PublishingTransactionRepository

/// 받은 달의 내역을 들고 있다가, 바뀌면 구독한 곳에 내보내는 구현. 무엇이 바뀔 때 어떤 값을 내보낼지는 여기서만 정한다.
/// 가져오고 저장하는 일은 `TransactionDataSource`에 맡긴다. 여러 화면이 같은 내역을 보도록 App이 하나만 만든다.
public actor PublishingTransactionRepository {

    /// 달마다 받아 둔 내역. 값을 넣으면 구독한 곳에 바로 나간다. 아직 안 받은 달은 키가 없고, 내역이 없는 달은 빈 배열이다.
    private nonisolated(unsafe) let transactionsByMonth = CurrentValueSubject<[YearMonth: [Transaction]], Never>([:])

    /// 내역을 가져오고 저장하는 곳. 서버일 수도, Mock일 수도 있다.
    private let dataSource: any TransactionDataSource

    /// 아무 달도 받지 않은 채로 시작한다.
    public init(dataSource: any TransactionDataSource) {
        self.dataSource = dataSource
    }
}

// MARK: - TransactionRepository

extension PublishingTransactionRepository: TransactionRepository {

    /// 최근 날짜가 먼저 오고, 같은 날은 나중에 추가한 내역이 먼저 온다. 다른 달만 바뀌면 내보내지 않는다.
    public nonisolated func transactionsPublisher(in month: YearMonth) -> AnyPublisher<[Transaction], Never> {
        self.transactionsByMonth
            .compactMap { $0[month] }
            .removeDuplicates()
            .map { $0.sorted { ($0.date, $0.id) > ($1.date, $1.id) } }
            .eraseToAnyPublisher()
    }

    /// 받는 중인 달을 또 부르면 다시 요청하므로, 중복 조회는 부르는 쪽이 막는다.
    public func loadIfNeeded(in month: YearMonth) async throws {
        guard self.transactionsByMonth.value[month] == nil else {
            return
        }

        let transactions = try await self.dataSource.fetchMonthlyTransactions(in: month)
        self.transactionsByMonth.value[month] = transactions
    }

    public func reloadLoadedMonths() async throws {
        let months = Array(self.transactionsByMonth.value.keys)

        let results = await withTaskGroup(of: (YearMonth, Result<[Transaction], any Error>).self) { group in
            for month in months {
                group.addTask { [dataSource = self.dataSource] in
                    do {
                        return try await (month, .success(dataSource.fetchMonthlyTransactions(in: month)))
                    } catch {
                        return (month, .failure(error))
                    }
                }
            }

            var results: [YearMonth: Result<[Transaction], any Error>] = [:]
            for await (month, result) in group {
                results[month] = result
            }
            return results
        }

        // 실패한 달과 기다리는 동안 새로 받은 달은 그대로 둔다.
        let reloaded = results.compactMapValues { try? $0.get() }
        self.transactionsByMonth.send(self.transactionsByMonth.value.merging(reloaded) { $1 })

        // 받은 달을 반영한 뒤에 실패를 알린다.
        for result in results.values {
            _ = try result.get()
        }
    }

    public func fetchRecentTransactions(in category: TransactionCategory) async throws -> [Transaction] {
        try await self.dataSource.fetchRecentTransactions(in: category)
    }

    public func add(_ transactions: [TransactionSubmission]) async throws {
        let added = try await self.dataSource.add(transactions)

        var transactionsByMonth = self.transactionsByMonth.value
        for transaction in added {
            // 안 받은 달은 건너뛴다. 그 달을 불러올 때 같이 온다.
            transactionsByMonth[YearMonth(containing: transaction.date)]?.append(transaction)
        }
        self.transactionsByMonth.send(transactionsByMonth)
    }

    public func update(_ transaction: Transaction) async throws {
        let updated = try await self.dataSource.update(transaction)

        // 수정한 내역의 날짜가 다른 달로 바뀌었을 수 있다. 원래 어느 달에 있었는지 모르므로, 모든 달에서 빼고 새 날짜의 달에 넣는다.
        var transactionsByMonth = self.transactionsByMonth.value.mapValues { $0.filter { $0.id != updated.id } }
        transactionsByMonth[YearMonth(containing: updated.date)]?.append(updated)
        self.transactionsByMonth.send(transactionsByMonth)
    }

    public func delete(id: Transaction.ID) async throws {
        try await self.dataSource.delete(id: id)

        self.transactionsByMonth.send(self.transactionsByMonth.value.mapValues { $0.filter { $0.id != id } })
    }
}
