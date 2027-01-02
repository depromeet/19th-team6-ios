import SwiftUI

import CategoryFeature
import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - EditTransactionSheet

/// 저장해 둔 내역을 고치거나 지우는 바텀시트. 끝나면 토스트를 띄우고 스스로 닫힌다.
struct EditTransactionSheet: View {

    /// 키보드를 받는 칸.
    private enum Field {

        /// 내용 칸.
        case content

        /// 금액 칸.
        case amount
    }

    /// 이 시트 위에 띄우는 시트.
    enum Sheet: Identifiable {

        /// 카테고리 선택.
        case category

        /// 날짜 선택.
        case date

        var id: Self { self }
    }

    /// 시트 상태.
    @State private var viewModel: EditTransactionViewModel

    /// 지금 띄운 시트. 없으면 `nil`이다.
    @State private var presentedSheet: Sheet?

    /// 삭제 확인을 띄웠는지.
    @State private var isShowingDeleteConfirmation = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 키보드를 받은 칸. 키보드가 없으면 `nil`이다.
    @FocusState private var focusedField: Field?

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 시트를 띄운 화면의 토스트를 띄운다. 시트가 닫힌 뒤에도 보인다.
    @Environment(\.showToast) private var showToast

    /// 수정 시트를 만든다.
    init(viewModel: EditTransactionViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: .s24) {
            DSSheetHeader(title: "내역 수정") {
                self.dismiss()
            }

            self.fields
            self.buttons
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, self.focusedField == nil ? .s6 : .s16)
        .disabled(self.viewModel.isSubmitting)
        .presentationDetents([.height(self.focusedField == nil ? Layout.sheetHeight : Layout.editingSheetHeight)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
        .interactiveDismissDisabled(self.viewModel.isSubmitting)
        .sheet(item: self.$presentedSheet, content: self.sheetContent)
        .toastStack(self.$toasts)
        .dsAlert(
            isPresented: self.$isShowingDeleteConfirmation,
            title: "내역을 삭제할까요?",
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

// MARK: - 입력 칸

private extension EditTransactionSheet {

    /// 입력 중인 값. 칸에서 바꾸면 ViewModel에 반영한다.
    var draft: Binding<EditTransactionDraft> {
        Binding(get: { self.viewModel.draft }, set: { self.viewModel.updateDraft($0) })
    }

    // TODO: 그룹에 공유한 내역을 볼 화면이 생기면 날짜 아래에 "그룹에 공유" 칸 넣기
    /// 입력 칸들. 키보드가 올라와 자리가 좁아지면 이 영역만 스크롤된다.
    var fields: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: .s16) {
                    self.field("카테고리") { self.categoryButton }
                    self.field("내용") { self.contentField }
                        .id(Field.content)
                    self.field("금액") {
                        self.amountField

                        if self.viewModel.draft.hasReachedMaximumAmount {
                            Text(LedgerPolicy.maximumAmountMessage)
                                .typography(.caption2, weight: .medium)
                                .foregroundStyle(.textIconDanger)
                        }
                    }
                    self.field("날짜") { self.dateButton }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollEdgeFade()
            // 금액을 누르면 내용과 금액이 같이 보이게 올린다.
            .onChange(of: self.focusedField) { _, field in
                if field == .amount {
                    withAnimation { proxy.scrollTo(Field.content, anchor: .top) }
                }
            }
        }
    }

    /// 이름이 위에 붙은 칸.
    func field(_ label: String, @ViewBuilder input: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: .s8) {
            Text(label)
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconSecondary)

            input()
        }
    }

    /// 고른 카테고리. 누르면 카테고리 선택 시트를 띄운다.
    var categoryButton: some View {
        let category = self.viewModel.draft.category

        return self.sheetButton(category.name, icon: CategoryIcon(iconKey: category.iconKey), sheet: .category)
            .accessibilityLabel("카테고리 변경, \(category.name)")
    }

    /// 내역 날짜. 누르면 날짜 선택 시트를 띄운다.
    var dateButton: some View {
        let date = LedgerDateFormat.day(self.viewModel.draft.date)

        return self.sheetButton(date, sheet: .date)
            .accessibilityLabel("날짜 변경, \(date)")
    }

    /// 지금 값을 보여 주고, 누르면 `sheet`를 띄우는 칸.
    func sheetButton(_ title: String, icon: CategoryIcon? = nil, sheet: Sheet) -> some View {
        Button {
            self.focusedField = nil
            self.presentedSheet = sheet
        } label: {
            HStack(spacing: .s8) {
                if let icon {
                    IconView(icon, size: .s24)
                }

                Text(title)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                IconView(.chevronRight, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
            .padding(.s16)
            .background(.bgWt, in: .rect(cornerRadius: .r8))
            .overlay {
                RoundedRectangle(cornerRadius: .r8)
                    .strokeBorder(.borderDefault, lineWidth: Layout.borderWidth)
            }
            .contentShape(.rect(cornerRadius: .r8))
        }
        .buttonStyle(.dsPlain)
    }

    /// 내용 칸. 글자 수는 입력하는 동안만 보인다.
    var contentField: some View {
        InputTextField(
            "입력해 주세요",
            text: self.draft.content,
            limit: LedgerPolicy.maximumContentLength,
            showsCount: self.focusedField == .content
        )
        .focused(self.$focusedField, equals: .content)
        .submitLabel(.next)
        .onSubmit { self.focusedField = .amount }
    }

    /// 금액 칸. 금액을 입력하면 앞에 부호가 붙는다.
    var amountField: some View {
        let draft = self.viewModel.draft

        return HStack(spacing: .s2) {
            HStack(spacing: 0) {
                if draft.amount > 0 {
                    Text(draft.category.type.amountSign)
                }

                AmountTextField(
                    amount: self.draft.amount,
                    prompt: Text("입력해 주세요").foregroundStyle(.textIconTertiary),
                    maximumAmount: LedgerPolicy.maximumAmount
                )
                .focused(self.$focusedField, equals: .amount)
                .accessibilityLabel("금액")
            }
            .typography(.body3, weight: draft.amount > 0 ? .semibold : .medium)
            .foregroundStyle(draft.category.type.amountColor)

            Text("원")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconSecondary)
        }
        .inputFieldStyle(
            isFocused: self.focusedField == .amount,
            showsClearButton: draft.amount > 0,
            isInvalid: draft.hasReachedMaximumAmount
        ) {
            self.focusedField = .amount
        } onClear: {
            self.draft.amount.wrappedValue = 0
        }
    }
}

// MARK: - 시트

private extension EditTransactionSheet {

    /// `sheet`에 맞는 시트.
    @ViewBuilder
    func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .category:
            SelectCategorySheet(
                viewModel: self.viewModel.makeSelectCategoryViewModel(self.viewModel.draft.category)
            ) { category in
                self.draft.category.wrappedValue = category
                self.presentedSheet = nil
            }
        case .date:
            DateWheelSheet(selectedDate: self.viewModel.draft.date, showsDay: true) { date in
                self.draft.date.wrappedValue = date
            }
        }
    }
}

// MARK: - 저장과 삭제

private extension EditTransactionSheet {

    /// 입력한 값을 저장하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    func save() async {
        do {
            guard try await self.viewModel.save() else {
                return
            }

            self.showToast("내역을 수정했어요")
            self.dismiss()
        } catch {
            self.toasts.append(ToastItem(message: "내역을 수정하지 못했어요. 다시 시도해주세요"))
        }
    }

    /// 내역을 지우고 시트를 닫는다. 실패하면 시트를 그대로 두고 안내한다.
    func delete() async {
        do {
            guard try await self.viewModel.delete() else {
                return
            }

            self.showToast("내역을 삭제했어요")
            self.dismiss()
        } catch {
            self.toasts.append(ToastItem(message: "내역을 삭제하지 못했어요. 다시 시도해주세요"))
        }
    }
}

// MARK: - Layout

/// 내역 수정 시트의 Figma 값. 시트 높이는 시안에서 홈 인디케이터 34와, 아직 없는 "그룹에 공유" 칸 100을 뺀 값이다.
/// 키보드가 올라오면 시스템이 키보드만큼 시트를 더 키우므로, 시안의 최대 710에서 키보드 336을 뺀 값을 쓴다.
private enum Layout {

    static let sheetHeight: CGFloat = 550
    static let editingSheetHeight: CGFloat = 374

    static let deleteButtonWidth: CGFloat = 96
    static let borderWidth: CGFloat = 1
}
