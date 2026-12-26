// MARK: - TransactionRemoteError

/// 서버 구현의 Repository가 던지는 실패.
enum TransactionRemoteError: Error {

    /// 아직 서버에 연결하지 않은 동작을 불렀다.
    case notImplemented
}
