import SwiftUI

import DesignSystem
import UserDomain

// MARK: - LoginFlowView

/// 로그인에서 시작해 신규 회원의 가입 완료까지 한 흐름으로 잇는다.
/// 가입이 필요한 회원이면 `viewModel`이 `signUpViewModel`을 새로 만든다. 그러면 로그인 위에 약관 동의가 열린다.
///
/// ```swift
/// LoginFlowView(viewModel: self.loginViewModel, onComplete: openHome)
/// ```
public struct LoginFlowView: View {

    /// 로그인 위에 쌓인 화면. 비어 있으면 로그인이 보인다.
    @State private var path: [LoginRoute] = []
    /// 동작 줄이기를 켜면 완료 직후 최종 장면을 표시한다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 로그인 화면에만 띄우는 토스트 목록이다.
    @State private var toasts: [ToastItem] = []

    /// 로그인과 진행 중인 가입의 상태다.
    private let viewModel: LoginViewModel
    /// 로그인이나 가입을 마친 뒤의 경로는 앱이 정한다.
    private let onComplete: () -> Void

    /// 로그인 상태와, 로그인이나 가입을 마쳤을 때 할 일을 받는다.
    public init(viewModel: LoginViewModel, onComplete: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onComplete = onComplete
    }

    /// 성공한 시점에만 완료 장면을 시작한다.
    private var registeredName: String? {
        if case let .completed(name) = self.viewModel.signUpViewModel?.submissionState { return name }
        return nil
    }

    /// 이름 입력과 완료 장면의 전환에 같은 재생 시각을 사용한다.
    public var body: some View {
        KeyframeAnimator(initialValue: 0.0, trigger: self.registeredName) { elapsed in
            self.scene(elapsed: elapsed)
        } keyframes: { _ in
            LinearKeyframe(LoginMotion.signUpDuration, duration: LoginMotion.signUpDuration)
        }
        // 로그인과 가입 완료만 배경이 어둡다.
        .preferredColorScheme(self.path.isEmpty || self.registeredName != nil ? .dark : .light)
        .onChange(of: self.viewModel.signUpViewModel.map(ObjectIdentifier.init), initial: true) { _, id in
            self.restart(hasSignUp: id != nil)
        }
        .onChange(of: self.viewModel.notice) { _, notice in
            guard let notice else {
                return
            }

            self.toasts.append(ToastItem(message: notice.message, kind: notice == .failed ? .failure : .success))
        }
        .alert("다시 로그인해 주세요", isPresented: self.needsLogin) {
            Button("확인", role: .cancel) {}
        }
        .alert(
            "이미 가입된 계정이에요",
            isPresented: self.needsRegistrationReview,
            presenting: self.existingRegistration
        ) { _ in
            Button("확인", role: .cancel) {}
        } message: { registration in
            Text(self.existingRegistrationMessage(registration))
        }
    }

    /// 완료 장면 위에서 이름 입력까지 쌓인 화면을 통째로 내린다.
    private func scene(elapsed: Double) -> some View {
        let motion = self.motion(elapsed: elapsed)
        return self.stack
            .environment(\.signUpMotion, motion)
            .offset(y: Layout.contentTravel * motion.travel)
            .opacity(motion.contentOpacity)
            .accessibilityHidden(self.registeredName != nil)
            // 완료 장면이 나타나도 내려가는 화면의 자리가 바뀌지 않게 배경으로 둔다.
            .background {
                if let name = self.registeredName {
                    SignUpCompletionView(name: name, motion: motion, onComplete: self.onComplete)
                }
            }
    }

    /// 가입을 마치기 전에는 전환을 시작하지 않은 상태로 둔다.
    private func motion(elapsed: Double) -> LoginMotion {
        guard self.registeredName != nil else {
            return LoginMotion(elapsed: 0)
        }

        return LoginMotion(elapsed: self.reduceMotion ? LoginMotion.signUpDuration : elapsed)
    }
}

// MARK: - 화면 이동

private extension LoginFlowView {

    /// 로그인을 바닥에 두고 가입 화면을 쌓는다.
    var stack: some View {
        NavigationStack(path: self.$path) {
            LoginView { self.logIn(with: $0) }
                .toastStack(self.$toasts)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: LoginRoute.self) { route in
                    self.screen(for: route)
                }
        }
        // 완료 장면에서 상태바가 밝아져도 내려가는 화면의 바탕은 그대로 둔다.
        .environment(\.colorScheme, .light)
    }

    /// 경로에 맞는 가입 화면. 뒤로 가기는 각 화면이 스스로 처리한다.
    @ViewBuilder
    func screen(for route: LoginRoute) -> some View {
        if let viewModel = self.viewModel.signUpViewModel {
            switch route {
            case .agreements:
                SignUpAgreementsView(
                    viewModel: viewModel,
                    onOpenDocument: { self.push(.document($0)) },
                    onNext: { self.push(.name) }
                )
            case let .document(kind):
                SignUpDocumentView(viewModel: viewModel, kind: kind)
            case .name:
                SignUpNameView(viewModel: viewModel)
            }
        }
    }

    /// 가입할 필요가 없는 회원이면 로그인하자마자 마친다.
    func logIn(with provider: LoginProvider) {
        Task {
            if await self.viewModel.logIn(with: provider) { self.onComplete() }
        }
    }

    /// 버튼을 연달아 눌러도 같은 화면은 한 번만 쌓는다.
    func push(_ route: LoginRoute) {
        guard self.path.last != route else {
            return
        }

        self.path.append(route)
    }

    /// 새 가입이 시작되면 약관 동의부터 연다. 가입이 끝나 비워질 때는 완료 장면 뒤에서 바로 로그인으로 되돌린다.
    func restart(hasSignUp: Bool) {
        if hasSignUp {
            self.path = [.agreements]
        } else {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { self.path.removeAll() }
        }
    }
}

// MARK: - 안내

private extension LoginFlowView {

    /// 인증이 만료됐을 때만 참이다. 안내를 닫으면 쌓인 화면을 비워 로그인으로 돌아간다.
    var needsLogin: Binding<Bool> {
        Binding(
            get: {
                !self.path.isEmpty && self.viewModel.signUpViewModel?
                    .submissionState == .failed(.authenticationRequired)
            },
            set: { shown in
                if !shown { self.path.removeAll() }
            }
        )
    }

    /// 이미 가입된 계정에 저장된 정보. 방금 제출한 값과 다를 때만 있다.
    var existingRegistration: SignUpRegistration? {
        guard case let .alreadyRegistered(registration) = self.viewModel.signUpViewModel?.submissionState else {
            return nil
        }

        return registration
    }

    /// 저장된 정보를 안내하는 동안 참이다. 안내를 닫으면 그 이름으로 가입을 마친다.
    var needsRegistrationReview: Binding<Bool> {
        Binding(
            get: { self.existingRegistration != nil },
            set: { shown in
                if !shown { self.viewModel.signUpViewModel?.acceptExistingRegistration() }
            }
        )
    }

    /// 방금 고친 값 대신 쓰이는 이름과 알림 수신 여부를 알린다.
    func existingRegistrationMessage(_ registration: SignUpRegistration) -> String {
        let marketing = registration.agreesToMarketing ? "받음" : "받지 않음"
        return "처음 가입한 정보로 시작할게요.\n이름: \(registration.name)\n이벤트 알림: \(marketing)\n마이에서 바꿀 수 있어요."
    }
}

// MARK: - LoginRoute

/// 로그인 위에 쌓을 수 있는 화면이다.
private enum LoginRoute: Hashable {

    /// 약관 동의.
    case agreements
    /// 약관 동의에서 여는 문서의 전문.
    case document(ServiceDocument.Kind)
    /// 이름 입력.
    case name
}

// MARK: - 전환 시각

extension EnvironmentValues {

    /// 가입 완료 전환의 재생 시각. 쌓인 화면의 하단 버튼이 본문과 다른 속도로 내려가는 데 쓴다.
    @Entry var signUpMotion = LoginMotion(elapsed: 0)
}

// MARK: - Layout

/// 완료 장면에서 입력 화면이 내려가는 거리다.
private enum Layout {

    static let contentTravel: CGFloat = 760
}
