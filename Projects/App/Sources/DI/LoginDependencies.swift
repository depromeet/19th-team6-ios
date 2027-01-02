import Foundation
import os

import LoginFeature
import MoongChiNetwork
import SocialAuthProvider
import UserDataProvider
import UserDomain

// MARK: - LoginDependencies

/// 로그인하기 전부터 앱이 꺼질 때까지 쓰는 의존성이다. 로그인한 회원의 데이터를 담는 `DIContainer`와 달리 앱이 하나만 만든다.
struct LoginDependencies {

    /// 로그인한 회원의 토큰을 붙여 보내는 통로다.
    let client: APIClient
    /// 카카오톡에서 돌아올 때 받은 주소를 넘길 곳이다.
    let kakaoAuthenticator: KakaoAuthenticator

    /// 로그인을 관리하는 저장소다.
    private let loginRepository: any LoginRepository
    /// 로그인하고 가입을 마칠 때까지 같은 기록을 쓴다.
    private let completionRecord = SignUpCompletionRecord()

    /// 토큰을 저장하는 곳 하나를 로그인과 재발급, 요청이 함께 쓰도록 잇는다.
    init() {
        let publicClient = APIClient(baseURL: AppServer.baseURL)
        let tokenStore = KeychainAuthTokenStore(service: "com.dpm19th6team.moongchi")
        let tokenProvider = ReissuingAccessTokenProvider(client: publicClient, tokenStore: tokenStore)

        self.client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: tokenProvider)
        self.kakaoAuthenticator = KakaoAuthenticator(appKey: Self.kakaoAppKey)
        self.loginRepository = RemoteLoginRepository(
            client: self.client,
            tokenStore: tokenStore,
            tokenProvider: tokenProvider,
            completionRecord: self.completionRecord
        )
    }

    /// `Secrets.xcconfig`에 적은 네이티브 앱 키다. 적지 않았으면 빈 문자열이고 카카오 로그인만 실패한다.
    private static var kakaoAppKey: String {
        let key = Bundle.main.object(forInfoDictionaryKey: "KakaoNativeAppKey") as? String ?? ""
        if key.isEmpty {
            Logger().warning("카카오 앱 키가 없습니다. Projects/App/Config/App.xcconfig를 보고 Secrets.xcconfig를 만드세요.")
        }
        return key
    }
}

// MARK: - 화면 상태

extension LoginDependencies {

    /// 앱의 첫 화면을 정하는 상태를 만든다. 홈을 열 때마다 `DIContainer`를 새로 만들어 앞사람의 데이터가 남지 않게 한다.
    func makeRootViewModel() -> RootViewModel {
        RootViewModel(
            checkSavedLoginUseCase: CheckSavedLoginUseCaseImpl(repository: self.loginRepository),
            observeLoginExpirationUseCase: ObserveLoginExpirationUseCaseImpl(repository: self.loginRepository),
            makeLoginViewModel: self.makeLoginViewModel,
            makeHome: { HomeDependencies(client: self.client, loginRepository: self.loginRepository) }
        )
    }

    /// 로그인 화면의 상태를 만든다.
    private func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(
            logInWithKakaoUseCase: LogInUseCaseImpl(
                authenticator: self.kakaoAuthenticator,
                repository: self.loginRepository
            ),
            makeSignUpViewModel: self.makeSignUpViewModel
        )
    }

    /// 회원가입 화면의 상태를 만든다. 로그인할 때 받은 토큰으로 가입을 요청한다.
    private func makeSignUpViewModel() -> SignUpViewModel {
        SignUpViewModel(
            signUpUseCase: SignUpUseCaseImpl(
                repository: RemoteSignUpRepository(client: self.client, completionRecord: self.completionRecord)
            ),
            fetchServiceDocumentUseCase: FetchServiceDocumentUseCaseImpl(
                repository: RemoteServiceDocumentRepository(client: self.client)
            )
        )
    }
}
