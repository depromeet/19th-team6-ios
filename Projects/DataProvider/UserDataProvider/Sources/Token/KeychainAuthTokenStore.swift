import Foundation
import Security

// MARK: - KeychainAuthTokenStore

/// 토큰 한 쌍을 Keychain 항목 하나에 저장한다. 둘을 나눠 저장하면 하나만 바뀐 채로 남을 수 있다.
/// Keychain의 값은 앱을 지워도 남는다.
public struct KeychainAuthTokenStore: Sendable {

    /// 저장할 항목을 구분하는 이름이다.
    private let service: String

    /// 항목의 이름을 받는다. 보통 앱의 번들 ID를 쓴다.
    public init(service: String) {
        self.service = service
    }

    /// 토큰 항목을 가리키는 조건이다.
    private var query: [CFString: Any] {
        [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: self.service,
            kSecAttrAccount: "authTokens"
        ]
    }
}

// MARK: - AuthTokenStore

extension KeychainAuthTokenStore: AuthTokenStore {

    /// 항목이 없으면 `nil`을 돌려주고, 기기가 잠겨 있는 등 읽지 못하면 에러를 던진다.
    public func load() throws -> AuthTokens? {
        var query = self.query
        query[kSecReturnData] = true

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status != errSecItemNotFound else {
            return nil
        }
        guard status == errSecSuccess, let data = item as? Data else {
            throw KeychainError(status: status)
        }

        return try JSONDecoder().decode(AuthTokens.self, from: data)
    }

    /// 있는 항목을 고치고, 없을 때만 새로 만든다. 지우고 만들면 중간에 실패했을 때 토큰을 잃는다.
    public func save(_ tokens: AuthTokens) throws {
        let attributes: [CFString: Any] = try [
            kSecValueData: JSONEncoder().encode(tokens),
            // 다른 기기로 옮기지 않고, 재시동한 뒤 한 번 잠금을 풀면 읽을 수 있다.
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        var status = SecItemUpdate(self.query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            let item = self.query.merging(attributes) { _, new in new }
            status = SecItemAdd(item as CFDictionary, nil)
        }
        guard status == errSecSuccess else {
            throw KeychainError(status: status)
        }
    }

    /// 로그인하지 않은 상태에서 불러도 성공으로 본다.
    public func delete() throws {
        let status = SecItemDelete(self.query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError(status: status)
        }
    }
}

// MARK: - KeychainError

/// Keychain이 요청을 처리하지 못했다.
struct KeychainError: Error {

    /// Keychain이 준 실패 코드다. 예: `-25308`(기기가 잠겨 있어 읽을 수 없음).
    let status: OSStatus
}
