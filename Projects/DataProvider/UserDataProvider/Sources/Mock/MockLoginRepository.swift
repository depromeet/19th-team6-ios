import Combine

import UserDomain

// MARK: - MockLoginRepository

/// 데모에서 늘 로그인에 성공하고, 가입이 필요한 회원으로 본다. 로그인은 기기에 남지 않는다.
public struct MockLoginRepository: Sendable {

    /// 서버 없이 시작한다.
    public init() {}
}

// MARK: - LoginRepository

extension MockLoginRepository: LoginRepository {

    /// 데모는 늘 로그인 화면부터 시작한다.
    public var hasSavedLogin: Bool { false }

    /// 데모의 로그인은 만료되지 않는다.
    public var loginExpirationPublisher: AnyPublisher<Void, Never> {
        Empty().eraseToAnyPublisher()
    }

    /// 가입 화면까지 볼 수 있게 한다.
    public func logIn(with credential: SocialCredential) async throws -> LoginResult {
        .signUpRequired
    }

    /// 로그인이 기기에 남지 않아 기록할 것이 없다.
    public func completeSignUp() {}

    /// 지울 로그인이 없다.
    public func logOut() async {}
}
