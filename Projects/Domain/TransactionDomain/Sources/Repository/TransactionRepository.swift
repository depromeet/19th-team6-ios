import Combine

import FoundationExtension

// MARK: - TransactionRepository

/// 내역을 읽고 쓰는 규약. 데이터가 어디서 오는지는 모르고, 구현은 TransactionDataProvider 모듈에 둔다.
/// 내역을 추가, 수정, 삭제하면 그 달을 구독한 곳이 바뀐 내역을 받는다.
public protocol TransactionRepository: Sendable {

    /// `month`의 내역을 구독한다. 이미 받은 달이면 구독하자마자 받고, 안 받은 달이면 받아 온 뒤에 받는다.
    func transactionsPublisher(in month: YearMonth) -> AnyPublisher<[Transaction], Never>

    /// `month`를 아직 안 받았으면 받아 온다. 결과는 구독으로 받는다.
    func loadIfNeeded(in month: YearMonth) async throws

    /// 이미 받은 달을 모두 다시 받아 온다. 카테고리를 고치거나 지워서 내역에 담긴 카테고리가 달라졌을 때 쓴다.
    /// 결과는 구독으로 받는다. 실패한 달이 있으면 그 달만 받아 둔 내역을 그대로 두고, 나머지를 반영한 뒤 에러를 던진다.
    func reloadLoadedMonths() async throws

    /// `category`로 적은 내역 중 최근에 쓴 것부터 최대 14개를 가져온다. 내용과 금액이 같은 내역은 가장 최근 것 하나만 온다.
    /// 구독으로 받지 않고 바로 돌려받는다. 적은 내역이 없으면 빈 배열이다.
    func fetchRecentTransactions(in category: TransactionCategory) async throws -> [Transaction]

    /// 내역 여러 건을 한 번에 추가한다. 하나라도 실패하면 모두 저장하지 않고 에러를 던진다.
    /// - Parameter transactions: 저장할 내역. 저장하면서 붙은 `id`는 구독으로 받는 내역에 들어 있다.
    func add(_ transactions: [TransactionSubmission]) async throws

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
