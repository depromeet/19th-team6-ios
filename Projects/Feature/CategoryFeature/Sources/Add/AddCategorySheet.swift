import SwiftUI

import DesignSystem
import TransactionDomain

// MARK: - AddCategorySheet

/// 카테고리를 추가하는 바텀시트. 추가하면 토스트를 띄우고 스스로 닫힌다.
public struct AddCategorySheet: View {

    /// 시트 상태.
    @State private var viewModel: AddCategoryViewModel

    /// 추가에 성공했을 때 부른다. 띄운 쪽이 목록을 다시 가져온다.
    private let onComplete: () -> Void

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 이름 칸이 키보드를 받았는지.
    @FocusState private var isNameFocused: Bool

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 시트를 띄운 화면의 토스트를 띄운다. 시트가 닫힌 뒤에도 보인다.
    @Environment(\.showToast) private var showToast

    /// 추가 시트를 만든다. `onComplete`는 추가에 성공해 시트가 닫히기 직전에 한 번 불린다.
    public init(viewModel: AddCategoryViewModel, onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        CategoryForm(
            title: "\(self.viewModel.type.title) 카테고리 추가",
            draft: Binding(get: { self.viewModel.draft }, set: { self.viewModel.updateDraft($0) }),
            isSubmitting: self.viewModel.isSubmitting,
            isNameFocused: self.$isNameFocused
        ) {
            Button("추가하기") {
                Task { await self.add() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.viewModel.canAdd)
        }
        .toastStack(self.$toasts)
    }

    /// 카테고리를 추가하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    private func add() async {
        do {
            guard try await self.viewModel.add() else {
                return
            }

            self.onComplete()
            self.showToast("카테고리를 추가했어요")
            self.dismiss()
        } catch {
            self.toasts.append(ToastItem(message: "카테고리를 추가하지 못했어요. 다시 시도해주세요", kind: .failure))
        }
    }
}
