import SwiftUI

import DesignSystem

// MARK: - EditFavoriteSheet

/// 저장해 둔 즐겨찾기를 고치거나 지우는 바텀시트. 끝나면 토스트를 띄우고 스스로 닫힌다.
struct EditFavoriteSheet: View {

    /// 시트 상태.
    @State private var viewModel: EditFavoriteViewModel

    /// 수정이나 삭제에 성공했을 때 부른다. 띄운 쪽이 목록을 다시 가져온다.
    private let onComplete: () -> Void

    /// 삭제 확인을 띄웠는지.
    @State private var isShowingDeleteConfirmation = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 키보드를 받은 칸.
    @FocusState private var focusedField: FavoriteFormField?

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 시트를 띄운 화면의 토스트를 띄운다. 시트가 닫힌 뒤에도 보인다.
    @Environment(\.showToast) private var showToast

    /// 수정 시트를 만든다. `onComplete`는 수정이나 삭제에 성공해 시트가 닫히기 직전에 한 번 불린다.
    init(viewModel: EditFavoriteViewModel, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        FavoriteForm(
            title: "즐겨찾기 수정",
            draft: Binding(get: { self.viewModel.draft }, set: { self.viewModel.updateDraft($0) }),
            isSubmitting: self.viewModel.isSubmitting,
            focusedField: self.$focusedField,
            makeSelectCategoryViewModel: self.viewModel.makeSelectCategoryViewModel,
            onAmountLimitExceeded: {
                self.toasts.append(ToastItem(message: FavoritePolicy.maximumAmountMessage))
            },
            onClose: {
                self.dismiss()
            },
            buttons: {
                self.buttons
            }
        )
        .interactiveDismissDisabled(self.viewModel.isSubmitting)
        .toastStack(self.$toasts)
        .dsAlert(
            isPresented: self.$isShowingDeleteConfirmation,
            title: "즐겨찾기를 삭제할까요?",
            message: "삭제하면 되돌릴 수 없어요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.isShowingDeleteConfirmation = false
            Task { await self.delete() }
        }
    }

    /// 아래쪽 "삭제"와 "저장하기".
    private var buttons: some View {
        HStack(spacing: .s8) {
            Button("삭제") {
                self.focusedField = nil
                self.isShowingDeleteConfirmation = true
            }
            .buttonStyle(.ds(.outlined))
            .frame(width: Layout.deleteButtonWidth)

            Button("저장하기") {
                Task { await self.save() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.viewModel.canSave)
        }
    }
}

// MARK: - 저장과 삭제

private extension EditFavoriteSheet {

    /// 입력한 값을 저장하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    func save() async {
        do {
            guard try await self.viewModel.save() else {
                return
            }

            self.complete(message: "즐겨찾기를 수정했어요")
        } catch {
            self.toasts.append(ToastItem(message: "즐겨찾기를 수정하지 못했어요. 다시 시도해주세요"))
        }
    }

    /// 즐겨찾기를 지우고 시트를 닫는다. 실패하면 시트를 그대로 두고 안내한다.
    func delete() async {
        do {
            guard try await self.viewModel.delete() else {
                return
            }

            self.complete(message: "즐겨찾기를 삭제했어요")
        } catch {
            self.toasts.append(ToastItem(message: "즐겨찾기를 삭제하지 못했어요. 다시 시도해주세요"))
        }
    }

    /// 띄운 쪽에 끝났다고 알리고, `message`를 토스트로 띄우며 시트를 닫는다.
    func complete(message: String) {
        self.onComplete()
        self.showToast(message)
        self.dismiss()
    }
}

// MARK: - Layout

/// 수정 시트의 Figma 값.
private enum Layout {

    static let deleteButtonWidth: CGFloat = 96
}
