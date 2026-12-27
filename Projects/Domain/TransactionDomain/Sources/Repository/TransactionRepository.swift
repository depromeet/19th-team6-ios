import Combine
import Foundation

import FoundationExtension

// MARK: - TransactionRepository

/// 내역을 읽고 쓰는 규약. 데이터가 어디서 오는지는 모르고, 구현은 TransactionDataProvider 모듈에 둔다.
/// 내역을 추가, 수정, 삭제하면 그 달을 구독한 곳이 바뀐 내역을 받는다.
public protocol TransactionRepository: Sendable {

    /// `month`의 내역을 구독한다. 이미 받은 달이면 구독하자마자 받고, 안 받은 달이면 받아 온 뒤에 받는다.
    func transactionsPublisher(in month: YearMonth) -> AnyPublisher<[Transaction], Never>

    /// `month`를 아직 안 받았으면 받아 온다. 결과는 구독으로 받는다.
    func loadIfNeeded(in month: YearMonth) async throws

    /// 내역 여러 건을 한 번에 추가한다. 하나라도 실패하면 모두 저장하지 않고 에러를 던진다.
    /// - Parameter transactions: 저장하기 전의 내역. `id`는 저장할 때 붙으므로 아직 없고, 구독으로 받는 내역에는 들어 있다.
    func add(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
