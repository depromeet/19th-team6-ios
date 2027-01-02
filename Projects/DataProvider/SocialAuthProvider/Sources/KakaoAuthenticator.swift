import AuthenticationServices
import Foundation
import Synchronization
import UIKit

@preconcurrency import KakaoSDKAuth
@preconcurrency import KakaoSDKCommon
@preconcurrency import KakaoSDKUser

import UserDomain

// MARK: - KakaoAuthenticator

/// 카카오톡이나 카카오계정으로 로그인해 카카오의 accessToken을 받는다. 앱이 하나만 만들어 쓴다.
public struct KakaoAuthenticator: Sendable {

    /// 카카오 SDK를 쓸 준비를 한다. `appKey`는 카카오디벨로퍼스의 네이티브 앱 키다.
    public init(appKey: String) {
        KakaoSDK.initSDK(appKey: appKey)
    }

    /// 카카오톡이 로그인을 마치고 앱을 열 때 받은 주소를 SDK에 넘긴다. 넘기지 않으면 `authenticate()`가 끝나지 않는다.
    /// 카카오가 보낸 주소가 아니면 아무 일도 하지 않고 `false`를 돌려준다.
    @MainActor
    @discardableResult
    public func handleOpenURL(_ url: URL) -> Bool {
        AuthController.handleOpenUrl(url: url)
    }
}

// MARK: - SocialAuthenticator

extension KakaoAuthenticator: SocialAuthenticator {

    /// 카카오톡이 있으면 카카오톡으로, 없으면 웹에서 카카오계정으로 로그인한다.
    /// 사용자가 카카오톡에서 직접 앱으로 돌아오면 SDK가 알려 주지 않는다. 다시 시도할 때 앞의 작업을 취소해야 한다.
    @MainActor
    public func authenticate() async throws -> SocialCredential {
        do {
            let accessToken = try await self.requestAccessToken { completion in
                // 기본 방식은 카카오톡이 없어도 Safari로 안내 페이지를 열어 성공으로 처리한다.
                UserApi.shared.loginWithKakaoTalk(launchMethod: .UniversalLinkOnly, completion: completion)
            }
            return .kakao(accessToken: accessToken)
        } catch SdkError.ClientFailed(reason: .NotSupported, errorMessage: _) {
            let window = WebLoginWindow(scene: self.activeScene)
            AuthController.shared.presentationContextProvider = window
            defer { window.close() }

            let accessToken = try await self.requestAccessToken { completion in
                UserApi.shared.loginWithKakaoAccount(completion: completion)
            }
            return .kakao(accessToken: accessToken)
        }
    }
}

// MARK: - 카카오 SDK 호출

private extension KakaoAuthenticator {

    /// SDK가 로그인 결과를 알려 줄 때 부르는 함수다. 어느 스레드에서 부를지 정해져 있지 않다.
    typealias Completion = @Sendable (OAuthToken?, (any Error)?) -> Void

    /// 사용자가 보고 있는 앱 화면이다.
    @MainActor
    var activeScene: UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }

    /// 콜백으로 끝나는 SDK의 로그인을 기다려 accessToken만 꺼낸다.
    @MainActor
    func requestAccessToken(_ logIn: (@escaping Completion) -> Void) async throws -> String {
        try Task.checkCancellation()

        let reply = LoginReply()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                reply.wait(continuation)
                logIn { token, error in
                    if let token {
                        reply.finish(with: .success(token.accessToken))
                    } else {
                        reply.finish(with: .failure(Self.failure(from: error)))
                    }
                }
            }
        } onCancel: {
            reply.finish(with: .failure(CancellationError()))
        }
    }

    /// 로그인 화면을 닫거나 동의를 거절한 것은 실패가 아니라 취소로 바꾼다.
    static func failure(from error: (any Error)?) -> any Error {
        switch error as? SdkError {
        case .ClientFailed(reason: .Cancelled, errorMessage: _), .AuthFailed(reason: .AccessDenied, errorInfo: _):
            CancellationError()
        default:
            error ?? SdkError(reason: .Unknown)
        }
    }
}

// MARK: - LoginReply

/// SDK의 답과 작업 취소 중 먼저 온 것 하나만 전달한다. 기다리는 쪽은 한 번만 깨울 수 있다.
private final class LoginReply: Sendable {

    /// 어디까지 진행됐는지 나타낸다.
    private enum State: Sendable {

        case idle
        case waiting(CheckedContinuation<String, any Error>)
        case finished(Result<String, any Error>)
    }

    /// 지금 상태다. 답과 취소가 서로 다른 스레드에서 동시에 올 수 있어 잠그고 바꾼다.
    private let state = Mutex(State.idle)

    /// 답을 기다린다. 기다리기 전에 취소됐으면 바로 깨운다.
    func wait(_ continuation: CheckedContinuation<String, any Error>) {
        let result = self.state.withLock { state -> Result<String, any Error>? in
            if case let .finished(result) = state {
                return result
            }

            state = .waiting(continuation)
            return nil
        }
        if let result {
            continuation.resume(with: result)
        }
    }

    /// 결과를 전달한다. 이미 끝났으면 무시한다.
    func finish(with result: Result<String, any Error>) {
        let continuation = self.state.withLock { state -> CheckedContinuation<String, any Error>? in
            switch state {
            case .idle:
                state = .finished(result)
                return nil
            case let .waiting(continuation):
                state = .finished(result)
                return continuation
            case .finished:
                return nil
            }
        }
        continuation?.resume(with: result)
    }
}

// MARK: - WebLoginWindow

/// 카카오계정 로그인 페이지를 밝은 화면으로 띄우는 투명한 창이다.
/// 로그인 페이지는 아래 깔린 창의 화면 모드를 따라가는데, 로그인 화면은 상태바 때문에 앱의 창을 어둡게 쓴다.
@MainActor
private final class WebLoginWindow: NSObject, ASWebAuthenticationPresentationContextProviding {

    /// 로그인 페이지가 올라갈 창이다.
    private let window: UIWindow
    /// 로그인이 끝나면 다시 입력을 받을 앱의 창이다.
    private let appWindow: UIWindow?

    /// 지금 보이는 화면 위에 창을 띄운다.
    init(scene: UIWindowScene?) {
        self.appWindow = scene?.keyWindow
        self.window = scene.map { UIWindow(windowScene: $0) } ?? UIWindow()
        super.init()

        self.window.overrideUserInterfaceStyle = .light
        self.window.rootViewController = LightStatusBarViewController()
        self.window.isHidden = false
    }

    /// 로그인 페이지를 띄울 창을 시스템에 알려 준다.
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        self.window
    }

    /// 창을 치우고 앱의 창으로 입력을 돌려준다.
    func close() {
        self.window.isHidden = true
        self.appWindow?.makeKey()
    }
}

// MARK: - LightStatusBarViewController

/// 어두운 로그인 화면이 비치므로 상태바 글자를 흰색으로 둔다.
private final class LightStatusBarViewController: UIViewController {

    /// 상태바 글자색이다.
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}
