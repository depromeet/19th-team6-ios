import SwiftUI

import DesignSystem

// MARK: - AddFavoriteSheet

/// 즐겨찾기를 추가하는 바텀시트. 카테고리를 고른 뒤에 열리고, 추가하면 토스트를 띄우고 스스로 닫힌다.
struct AddFavoriteSheet: View {

    /// 시트 상태.
    @State private var viewModel: AddFavoriteViewModel

    /// 추가에 성공했을 때 부른다. 띄운 쪽이 목록을 다시 가져온다.
    private let onComplete: () -> Void

    /// 나가기 확인을 띄웠는지.
    @State private var isShowingDiscardConfirmation = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 키보드를 받은 칸.
    @FocusState private var focusedField: FavoriteFormField?

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 시트를 띄운 화면의 토스트를 띄운다. 시트가 닫힌 뒤에도 보인다.
    @Environment(\.showToast) private var showToast

    /// 추가 시트를 만든다. `onComplete`는 추가에 성공해 시트가 닫히기 직전에 한 번 불린다.
    init(viewModel: AddFavoriteViewModel, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FavoriteForm(
            title: "즐겨찾기 추가",
            draft: Binding(get: { self.viewModel.draft }, set: { self.viewModel.updateDraft($0) }),
            isSubmitting: self.viewModel.isSubmitting,
            focusedField: self.$focusedField,
            makeSelectCategoryViewModel: self.viewModel.makeSelectCategoryViewModel,
            onAmountLimitExceeded: {
                self.toasts.append(ToastItem(message: FavoritePolicy.maximumAmountMessage))
            },
            onClose: {
                self.focusedField = nil
                self.isShowingDiscardConfirmation = true
            },
            buttons: {
                self.button
            }
        )
        .task {
            self.focusedField = .content
        }
        .toastStack(self.$toasts)
        .dsAlert(
            isPresented: self.$isShowingDiscardConfirmation,
            title: "작성을 그만둘까요?",
            message: "지금까지 쓴 내용이 모두 지워져요",
            confirmTitle: "나가기",
            confirmVariant: .danger
        ) {
            self.isShowingDiscardConfirmation = false
            self.dismiss()
        }
        // 쓰던 내용이 확인 없이 사라지지 않게, 쓸어내려 닫지 못하게 한다.
        .interactiveDismissDisabled()
    }

    /// 금액을 쓰기 전이면 금액 칸으로 옮기는 "금액 입력하기", 그 뒤로는 "추가하기".
    @ViewBuilder
    private var button: some View {
        if self.viewModel.draft.amount == 0, self.focusedField != .amount {
            Button("금액 입력하기") {
                self.focusedField = .amount
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.viewModel.draft.trimmedContent.isEmpty)
        } else {
            Button("추가하기") {
                Task { await self.add() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.viewModel.canAdd)
        }
    }

    /// 즐겨찾기를 추가하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    private func add() async {
        do {
            guard try await self.viewModel.add() else {
                return
            }

            self.onComplete()
            self.showToast("즐겨찾기를 추가했어요")
            self.dismiss()
        } catch {
            self.toasts.append(ToastItem(message: "즐겨찾기를 추가하지 못했어요. 다시 시도해주세요"))
        }
    }
}
