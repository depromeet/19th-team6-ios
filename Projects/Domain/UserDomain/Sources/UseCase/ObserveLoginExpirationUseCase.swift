import Combine

// MARK: - ObserveLoginExpirationUseCase

/// 로그인이 만료되는 순간을 구독한다.
public protocol ObserveLoginExpirationUseCase: Sendable {

    /// 다시 로그인해야 할 때마다 받는다. 어느 화면의 요청에서 만료를 알았는지는 구분하지 않는다.
    func execute() -> AnyPublisher<Void, Never>
}

// MARK: - ObserveLoginExpirationUseCaseImpl

/// 저장소가 알리는 만료를 그대로 구독하게 하는 구현이다.
public struct ObserveLoginExpirationUseCaseImpl: Sendable {

    /// 로그인을 관리하는 저장소다.
    private let repository: any LoginRepository

    /// 만료를 알려 줄 저장소를 받는다.
    public init(repository: any LoginRepository) {
        self.repository = repository
    }
}

// MARK: - ObserveLoginExpirationUseCase

extension ObserveLoginExpirationUseCaseImpl: ObserveLoginExpirationUseCase {

    /// 구독한 뒤에 일어난 만료만 받는다.
    public func execute() -> AnyPublisher<Void, Never> {
        self.repository.loginExpirationPublisher
    }
}
