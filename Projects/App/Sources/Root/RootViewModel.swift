import Combine
import Foundation
import Observation

import LoginFeature
import UserDomain

// MARK: - RootViewModel

/// 로그인 상태에 따라 로그인과 홈 중 무엇을 보일지 정한다.
@Observable
final class RootViewModel {

    /// 지금 보일 화면과 그 화면의 상태다.
    enum Route {

        /// 스플래시부터 가입 완료까지.
        case login(LoginViewModel)
        /// 탭 화면.
        case home(HomeDependencies)
    }

    /// 지금 보일 화면.
    private(set) var route: Route

    /// 로그인할 때마다 처음 상태를 만든다.
    @ObservationIgnored private let makeLoginViewModel: () -> LoginViewModel

    /// 로그인한 회원의 탭 화면 상태를 만든다.
    @ObservationIgnored private let makeHome: () -> HomeDependencies

    /// 로그인 만료 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 남은 로그인이 있으면 홈부터, 없으면 로그인부터 시작한다.
    init(
        checkSavedLoginUseCase: any CheckSavedLoginUseCase,
        observeLoginExpirationUseCase: any ObserveLoginExpirationUseCase,
        makeLoginViewModel: @escaping () -> LoginViewModel,
        makeHome: @escaping () -> HomeDependencies
    ) {
        self.makeLoginViewModel = makeLoginViewModel
        self.makeHome = makeHome
        self.route = checkSavedLoginUseCase.execute() ? .home(makeHome()) : .login(makeLoginViewModel())

        observeLoginExpirationUseCase.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.requireLogin() }
            .store(in: &self.cancellables)
    }
}

// MARK: - 화면 전환

extension RootViewModel {

    /// 로그인이나 가입을 마치면 홈을 연다.
    func openHome() {
        self.route = .home(self.makeHome())
    }

    /// 로그인이 만료되면 로그인으로 돌아간다. 가입 중이었으면 이미 로그인 위에 있고, 가입 화면이 직접 안내한다.
    private func requireLogin() {
        guard case .home = self.route else {
            return
        }

        self.route = .login(self.makeLoginViewModel())
    }
}
