import Synchronization

@testable import UserDataProvider

// MARK: - InMemoryAuthTokenStore

/// 테스트에서 Keychain 대신 토큰을 메모리에 담는다.
final class InMemoryAuthTokenStore: AuthTokenStore {

    private let tokens: Mutex<AuthTokens?>

    init(_ tokens: AuthTokens?) {
        self.tokens = Mutex(tokens)
    }

    func load() -> AuthTokens? {
        self.tokens.withLock { $0 }
    }

    func save(_ tokens: AuthTokens) {
        self.tokens.withLock { $0 = tokens }
    }

    func delete() {
        self.tokens.withLock { $0 = nil }
    }
}
