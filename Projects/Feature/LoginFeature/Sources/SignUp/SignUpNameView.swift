import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - SignUpNameView

/// 초과한 입력도 그대로 보여 주고 오류를 필드 아래에 설명한다.
struct SignUpNameView: View {

    /// 입력과 재시도에 같은 가입 상태를 사용한다.
    let viewModel: SignUpViewModel
    /// 요청 실패를 표시한다.
    @State private var toasts: [ToastItem] = []
    /// 화면이 열리면 키보드를 연다.
    @FocusState private var focused: Bool

    /// 저장할 수 있는 이름을 입력하면 가입을 요청할 수 있다.
    var body: some View {
        SignUpStepView(
            title: "이름 입력",
            headline: "그룹 친구들에게\n어떤 이름으로 보일까요?",
            character: .thinking,
            spacing: .s24,
            buttonBottom: .s16,
            isBackDisabled: self.viewModel.submissionState == .submitting,
            canAdvance: self.viewModel.canSubmit,
            toasts: self.$toasts,
            onNext: self.submit
        ) {
            self.nameField
        }
        .task {
            await Task.yield()
            self.focused = self.viewModel.canEdit
        }
        .onChange(of: self.viewModel.canEdit) { _, canEdit in
            self.focused = canEdit
        }
        .onChange(of: self.viewModel.submissionState) { _, state in
            self.showFailureToast(for: state)
        }
    }

    /// 이름과 글자 수, 입력 규칙을 함께 표시한다.
    private var nameField: some View {
        let draft = self.viewModel.draft
        let hint: Color = draft.nameError == nil ? .textIconTertiary : .textIconDanger
        return VStack(alignment: .leading, spacing: .s8) {
            Text("이름").typography(.caption1, weight: .medium).foregroundStyle(.textIconSecondary)
            InputTextField(
                "이름을 입력해주세요",
                text: Binding(get: { self.viewModel.draft.name }, set: { self.viewModel.edit(name: $0) }),
                limit: ProfileNamePolicy.limit,
                showsClearButton: false,
                isInvalid: draft.nameError != nil,
                emphasizesFocus: false,
                allowsExceeding: true
            )
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .focused(self.$focused)
            .disabled(!self.viewModel.canEdit)
            .submitLabel(.next)
            .onSubmit(self.submit)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("이름")
            Text(draft.nameError ?? "한글, 영어, 숫자로 \(ProfileNamePolicy.limit)자까지 쓸 수 있어요")
                .typography(.caption2, weight: .medium).foregroundStyle(hint)
        }
    }

    /// 키보드와 버튼 모두 같은 검증을 거친다.
    private func submit() {
        Task { await self.viewModel.submit() }
    }

    // TODO: #63이 develop에 합쳐지면 실패 토스트에 `kind: .failure`를 넘겨 실패 아이콘으로 바꾼다.
    /// 이 화면에서 다시 시도할 수 있는 실패만 토스트로 알린다. 인증 만료는 알림창이 맡는다.
    private func showFailureToast(for state: SignUpViewModel.SubmissionState) {
        switch state {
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
