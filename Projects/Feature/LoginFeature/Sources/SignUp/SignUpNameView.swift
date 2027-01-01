import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - SignUpNameView

/// 초과한 입력도 그대로 보여 주고 오류를 필드 아래에 설명한다.
struct SignUpNameView: View {

    /// 입력과 재시도에 같은 가입 상태를 사용한다.
    let viewModel: SignUpViewModel
    /// 키보드의 제출 동작도 하단 버튼과 같은 경로로 보낸다.
    let submit: () -> Void
    /// 이름 단계로 들어오면 키보드를 연다.
    @FocusState private var focused: Bool

    /// 이름과 글자 수, 입력 규칙을 함께 표시한다.
    var body: some View {
        let draft = self.viewModel.draft
        let hint: Color = draft.nameError == nil ? .textIconTertiary : .textIconDanger
        VStack(alignment: .leading, spacing: .s8) {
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
            .disabled(!self.viewModel.canEditName)
            .submitLabel(.next)
            .onSubmit(self.submit)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("이름")
            Text(draft.nameError ?? "한글, 영어, 숫자로 \(ProfileNamePolicy.limit)자까지 쓸 수 있어요")
                .typography(.caption2, weight: .medium).foregroundStyle(hint)
        }
        .task {
            await Task.yield()
            self.focused = self.viewModel.canEditName
        }
        .onChange(of: self.viewModel.canEditName) { _, canEdit in
            self.focused = canEdit
        }
    }
}
