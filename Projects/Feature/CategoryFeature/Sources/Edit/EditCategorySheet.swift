import SwiftUI

import DesignSystem
import TransactionDomain

// MARK: - EditCategorySheet

/// 사용자가 추가한 카테고리를 고치거나 지우는 바텀시트. 끝나면 토스트를 띄우고 스스로 닫힌다.
public struct EditCategorySheet: View {

    /// 시트 상태.
    @State private var viewModel: EditCategoryViewModel

    /// 수정이나 삭제에 성공했을 때 부른다. 띄운 쪽이 목록을 다시 가져온다.
    private let onComplete: () -> Void

    /// 삭제 확인을 띄웠는지.
    @State private var isShowingDeleteConfirmation = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 이름 칸이 키보드를 받았는지.
    @FocusState private var isNameFocused: Bool

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 시트를 띄운 화면의 토스트를 띄운다. 시트가 닫힌 뒤에도 보인다.
    @Environment(\.showToast) private var showToast

    /// 수정 시트를 만든다. `onComplete`는 수정이나 삭제에 성공해 시트가 닫히기 직전에 한 번 불린다.
    public init(viewModel: EditCategoryViewModel, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        CategoryForm(
            title: "\(self.viewModel.category.type.title) 카테고리 수정",
            draft: Binding(get: { self.viewModel.draft }, set: { self.viewModel.updateDraft($0) }),
            isSubmitting: self.viewModel.isSubmitting,
            isNameFocused: self.$isNameFocused
        ) {
            self.buttons
        }
        .toastStack(self.$toasts)
        .dsAlert(
            isPresented: self.$isShowingDeleteConfirmation,
            title: "'\(self.viewModel.category.name)' 카테고리를 삭제할까요?",
            message: "이 카테고리로 기록한 내역은 '기타'로 옮겨져요",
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
                self.isNameFocused = false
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

private extension EditCategorySheet {

    /// 입력한 값을 저장하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    func save() async {
        do {
            guard try await self.viewModel.save() else {
                return
            }

            self.complete(message: "카테고리를 수정했어요")
        } catch {
            self.toasts.append(ToastItem(message: "카테고리를 저장하지 못했어요. 다시 시도해주세요", kind: .failure))
        }
    }

    /// 카테고리를 지우고 시트를 닫는다. 실패하면 시트를 그대로 두고 안내한다.
    func delete() async {
        do {
            guard try await self.viewModel.delete() else {
                return
            }

            self.complete(message: "카테고리를 삭제했어요")
        } catch {
            self.toasts.append(ToastItem(message: "카테고리를 삭제하지 못했어요. 다시 시도해주세요", kind: .failure))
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
