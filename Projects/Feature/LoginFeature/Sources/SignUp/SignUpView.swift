import SwiftUI

import DesignSystem
import FeatureUtils
import UserDomain

// MARK: - SignUpView

/// 신규 회원의 가입을 진행하고 시작하기를 누르면 호출한 쪽으로 제어를 돌려준다.
///
/// ```swift
/// SignUpView(viewModel: model, onComplete: openHome)
/// ```
public struct SignUpView: View {

    /// 가입을 닫기 전까지 같은 입력값을 공유한다.
    @State private var viewModel: SignUpViewModel
    /// 열람 중인 문서가 없으면 현재 가입 단계를 보여 준다.
    @State private var document: ServiceDocument.Kind?
    /// 이벤트 알림 변경과 요청 실패를 표시한다.
    @State private var toasts: [ToastItem] = []
    /// 약관에서 돌아가면 로그인을 다시 보여 준다.
    @Environment(\.dismiss) private var dismiss
    /// 동작 줄이기를 켜면 완료 직후 최종 장면을 표시한다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 가입을 마친 뒤의 경로는 앱이 정한다.
    private let onComplete: () -> Void

    /// 한 번의 가입에 사용할 상태와 완료 동작을 받는다.
    public init(viewModel: SignUpViewModel, onComplete: @escaping () -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onComplete = onComplete
    }

    /// 성공한 시점에만 완료 장면을 시작한다.
    private var registeredName: String? {
        if case let .completed(name) = self.viewModel.step { return name }
        return nil
    }

    /// 입력 화면과 완료 화면의 전환에 같은 재생 시각을 사용한다.
    public var body: some View {
        KeyframeAnimator(initialValue: 0.0, trigger: self.registeredName) { elapsed in
            self.scene(elapsed: elapsed)
        } keyframes: { _ in
            LinearKeyframe(LoginMotion.signUpDuration, duration: LoginMotion.signUpDuration)
        }
        .interactiveDismissDisabled()
        .preferredColorScheme(self.registeredName == nil ? .light : .dark)
        .onChange(of: self.viewModel.draft.consents.contains(.marketing)) { _, enabled in
            self.showMarketingToast(enabled: enabled)
        }
        .onChange(of: self.viewModel.step) { _, step in
            self.showFailureToast(for: step)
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

    /// 완료 장면 위에 입력 화면을 겹치고, 전환이 끝나면 입력 화면을 뺀다.
    private func scene(elapsed: Double) -> some View {
        let complete = self.registeredName != nil
        let motion = LoginMotion(elapsed: complete && self.reduceMotion ? LoginMotion.signUpDuration : elapsed)
        return ZStack {
            if let name = self.registeredName {
                SignUpCompletionView(name: name, motion: motion, onComplete: self.onComplete)
            } else {
                Color.bgPrimary.ignoresSafeArea()
            }
            if motion.elapsed < LoginMotion.signUpDuration {
                self.form(motion)
                    .allowsHitTesting(!complete)
                    .accessibilityHidden(complete)
            }
        }
    }
}

// MARK: - 안내

extension SignUpView {

    /// 인증이 만료됐을 때만 참이다. 안내를 닫으면 로그인으로 돌아간다.
    private var needsLogin: Binding<Bool> {
        Binding(
            get: { self.viewModel.step == .failed(.authenticationRequired) },
            set: { shown in
                if !shown { self.dismiss() }
            }
        )
    }

    /// 이미 가입된 계정에 저장된 정보. 방금 제출한 값과 다를 때만 있다.
    private var existingRegistration: SignUpRegistration? {
        guard case let .alreadyRegistered(registration) = self.viewModel.step else {
            return nil
        }

        return registration
    }

    /// 저장된 정보를 안내하는 동안 참이다. 안내를 닫으면 그 이름으로 가입을 마친다.
    private var needsRegistrationReview: Binding<Bool> {
        Binding(
            get: { self.existingRegistration != nil },
            set: { shown in
                if !shown { self.viewModel.acceptExistingRegistration() }
            }
        )
    }

    /// 방금 고친 값 대신 쓰이는 이름과 알림 수신 여부를 알린다.
    private func existingRegistrationMessage(_ registration: SignUpRegistration) -> String {
        let marketing = registration.agreesToMarketing ? "받음" : "받지 않음"
        return "처음 가입한 정보로 시작할게요.\n이름: \(registration.name)\n이벤트 알림: \(marketing)\n마이에서 바꿀 수 있어요."
    }

    /// 이벤트 알림 선택이 바뀐 날짜와 결과를 알린다. 예: "2027.01.01 이벤트 알림 수신 동의".
    private func showMarketingToast(enabled: Bool) {
        let date = Date.now.formatted(.verbatim(
            "\(year: .defaultDigits).\(month: .twoDigits).\(day: .twoDigits)",
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        ))
        let action = enabled ? "동의" : "해제"
        self.toasts.append(ToastItem(message: "\(date) 이벤트 알림 수신 \(action)"))
    }

    // TODO: #63이 develop에 합쳐지면 실패 토스트에 `kind: .failure`를 넘겨 실패 아이콘으로 바꾼다.
    /// 이 화면에서 다시 시도할 수 있는 실패만 토스트로 알린다. 인증 만료는 알림창이 맡는다.
    private func showFailureToast(for step: SignUpViewModel.Step) {
        switch step {
        case .failed(.invalidSubmission):
            self.toasts.append(ToastItem(message: "이름과 필수 약관 동의를 확인해 주세요."))
        case .failed(.disconnected):
            self.toasts.append(ToastItem(message: "인터넷 연결을 확인해 주세요"))
        case .failed(.unavailable):
            self.toasts.append(ToastItem(message: "가입하지 못했어요. 다시 시도해 주세요."))
        default:
            break
        }
    }
}

// MARK: - 가입 단계

extension SignUpView {

    /// 약관에서만 로그인으로 돌아갈 수 있다.
    private var isAgreementStep: Bool { self.viewModel.step == .agreements }

    /// 입력 단계에서 키보드가 올라오면 하단 버튼도 함께 이동한다.
    private func form(_ motion: LoginMotion) -> some View {
        NavigationStack {
            self.content
                .background(Color.bgPrimary)
                .toolbar {
                    self.header(self.isAgreementStep ? "약관 동의" : "이름 입력") {
                        if self.isAgreementStep {
                            self.dismiss()
                        } else {
                            self.viewModel.reviewAgreements()
                        }
                    }
                }
        }
        .fullScreenCover(item: self.$document) { kind in
            self.documentScreen(kind)
        }
        .environment(\.colorScheme, .light)
        .allowsHitTesting(self.viewModel.step != .submitting)
        .offset(y: Layout.contentTravel * motion.travel)
        .opacity(motion.contentOpacity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            self.nextButton(motion)
        }
    }

    /// 문서를 열 때 전문을 불러온다. 한 번 받은 문서는 다시 열어도 바로 보인다.
    private func documentScreen(_ kind: ServiceDocument.Kind) -> some View {
        let state = self.viewModel.documentState(for: kind)
        return NavigationStack {
            ServiceDocumentView(kind: kind, state: state) {
                Task { await self.viewModel.loadDocument(kind) }
            }
            .toolbar {
                self.header(state.value?.title ?? kind.title) { self.document = nil }
            }
        }
        .preferredColorScheme(.light)
        .task { await self.viewModel.loadDocument(kind) }
    }

    /// 단계별 조건을 채워야 눌리는 하단 버튼이다. 토스트를 이 버튼 바로 위에 띄운다.
    private func nextButton(_ motion: LoginMotion) -> some View {
        Button("다음") {
            if self.isAgreementStep {
                self.viewModel.continueToName()
            } else {
                self.submit()
            }
        }
        .buttonStyle(.ds(.primary))
        .disabled(!self.viewModel.canAdvance)
        .overlay(alignment: .top) {
            Color.clear.frame(height: 0)
                .toastStack(self.$toasts, bottomSpacing: .s8)
                .allowsHitTesting(false)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, self.isAgreementStep ? Space.s6.rawValue : Space.s16.rawValue)
        .background(Color.bgPrimary.ignoresSafeArea())
        .offset(y: Layout.buttonTravel * motion.travel)
        .opacity(motion.nextOpacity)
    }

    /// 약관, 이름 입력, 전문 화면에 같은 뒤로 가기 영역을 제공한다.
    @ToolbarContentBuilder
    private func header(_ title: String, back: @escaping () -> Void) -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            HStack(spacing: Layout.headerSpacing) {
                IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기", action: back)
                Text(title)
                    .typography(.body2, weight: .semibold)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .dsGlassHidden()
    }

    /// 제목 옆에 단계별 캐릭터를 표시한다.
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: self.isAgreementStep ? Space.s32.rawValue : Space.s24.rawValue) {
                HStack(spacing: .s16) {
                    Text(self.isAgreementStep ? "시작하기 전에\n약관을 확인해 주세요" : "그룹 친구들에게\n어떤 이름으로 보일까요?")
                        .typography(.title3, weight: .semibold)
                        .accessibilityAddTraits(.isHeader)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(character: self.isAgreementStep ? .salkka : .thinking).resizable()
                        .frame(width: Layout.character, height: Layout.character).accessibilityHidden(true)
                }
                if self.isAgreementStep {
                    SignUpAgreementsView(viewModel: self.viewModel, document: self.$document)
                } else {
                    SignUpNameView(viewModel: self.viewModel) { self.submit() }
                }
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// 키보드와 버튼 모두 같은 검증을 거친다.
    private func submit() {
        Task { await self.viewModel.submit() }
    }
}

// MARK: - Layout

/// 시안의 캐릭터 크기와 입력 레이어 이동 거리다.
private enum Layout {

    static let headerSpacing: CGFloat = 10
    static let character: CGFloat = 72
    static let contentTravel: CGFloat = 760
    static let buttonTravel: CGFloat = 330
}
