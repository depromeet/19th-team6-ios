import SwiftUI

import CategoryFeature
import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - FavoriteForm

/// 추가 시트와 수정 시트에서 같은 부분. 제목과 카테고리, 내용, 금액 칸을 그리고, 아래쪽 버튼은 시트가 넣는다.
struct FavoriteForm<Buttons: View>: View {

    /// 시트 제목. 예: "즐겨찾기 추가".
    let title: String

    /// 입력 중인 즐겨찾기.
    @Binding var draft: FavoriteDraft

    /// 서버에 보내는 중인지. 그동안은 입력하거나 시트를 내릴 수 없다.
    let isSubmitting: Bool

    /// 키보드를 받은 칸. 키보드가 없으면 `nil`이다.
    var focusedField: FocusState<FavoriteFormField?>.Binding

    /// 카테고리 변경 시트의 상태를 만든다. 지금 카테고리를 받는다.
    let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// 닫기를 눌렀을 때 할 일.
    let onClose: () -> Void

    /// 아래쪽 버튼.
    @ViewBuilder let buttons: Buttons

    /// 카테고리 변경 시트를 띄웠는지.
    @State private var isShowingCategorySheet = false

    /// 입력 칸들의 스크롤 위치.
    @State private var scrollPosition = ScrollPosition(edge: .top)

    var body: some View {
        VStack(spacing: .s24) {
            DSSheetHeader(title: self.title, onClose: self.onClose)
            self.fields
            self.buttons
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, self.focusedField.wrappedValue == nil ? .s6 : .s16)
        .disabled(self.isSubmitting)
        .presentationDetents([
            .height(self.focusedField.wrappedValue == nil ? Layout.sheetHeight : Layout.editingSheetHeight)
        ])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
        .sheet(isPresented: self.$isShowingCategorySheet) {
            SelectCategorySheet(viewModel: self.makeSelectCategoryViewModel(self.draft.category)) { category in
                self.draft.category = category
                self.isShowingCategorySheet = false
            }
        }
    }

    /// 입력 칸들. 키보드가 올라와 자리가 좁아지면 이 영역만 스크롤된다.
    private var fields: some View {
        ScrollView {
            VStack(spacing: .s16) {
                self.field("카테고리") { self.categoryButton }
                self.field("내용") { self.contentField }
                self.field("금액") {
                    self.amountField

                    if self.draft.hasReachedMaximumAmount {
                        Text(FavoritePolicy.maximumAmountMessage)
                            .typography(.caption2, weight: .medium)
                            .foregroundStyle(.textIconDanger)
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollPosition(self.$scrollPosition)
        // 금액 칸 아래에 생긴 안내 문구가 가려지지 않게 맨 아래로 옮긴다.
        .onChange(of: self.draft.hasReachedMaximumAmount) { _, hasReached in
            if hasReached {
                self.scrollPosition.scrollTo(edge: .bottom)
            }
        }
        .scrollEdgeFade()
    }

    /// 이름이 위에 붙은 칸.
    private func field(_ label: String, @ViewBuilder input: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: .s8) {
            Text(label)
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconSecondary)

            input()
        }
    }

    /// 고른 카테고리. 누르면 카테고리 변경 시트를 띄운다.
    private var categoryButton: some View {
        Button {
            self.focusedField.wrappedValue = nil
            self.isShowingCategorySheet = true
        } label: {
            HStack(spacing: .s8) {
                IconView(CategoryIcon(iconKey: self.draft.category.iconKey), size: .s24)

                Text(self.draft.category.name)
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
        .accessibilityLabel("카테고리 변경, \(self.draft.category.name)")
    }

    /// 내용 칸. 글자 수는 입력하는 동안만 보인다.
    private var contentField: some View {
        InputTextField(
            "입력해 주세요",
            text: self.$draft.content,
            limit: FavoritePolicy.maximumContentLength,
            showsCount: self.focusedField.wrappedValue == .content
        )
        .focused(self.focusedField, equals: .content)
        .submitLabel(.next)
        .onSubmit { self.focusedField.wrappedValue = .amount }
    }

    /// 금액 칸. 금액을 입력하면 앞에 부호가 붙는다.
    private var amountField: some View {
        HStack(spacing: .s2) {
            HStack(spacing: 0) {
                if self.draft.amount > 0 {
                    Text(self.draft.category.type.amountSign)
                }

                AmountTextField(
                    amount: self.$draft.amount,
                    prompt: Text("입력해 주세요").foregroundStyle(.textIconTertiary),
                    maximumAmount: FavoritePolicy.maximumAmount
                )
                .focused(self.focusedField, equals: .amount)
                .accessibilityLabel("금액")
            }
            .typography(.body3, weight: self.draft.amount > 0 ? .semibold : .medium)
            .foregroundStyle(self.draft.category.type.amountColor)

            Text("원")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconSecondary)
        }
        .inputFieldStyle(
            isFocused: self.focusedField.wrappedValue == .amount,
            showsClearButton: self.draft.amount > 0,
            isInvalid: self.draft.hasReachedMaximumAmount
        ) {
            self.focusedField.wrappedValue = .amount
        } onClear: {
            self.draft.amount = 0
        }
    }
}

// MARK: - FavoriteFormField

/// 즐겨찾기 시트에서 키보드를 받는 칸.
enum FavoriteFormField {

    /// 내용 칸.
    case content

    /// 금액 칸.
    case amount
}

// MARK: - Layout

/// 추가 시트와 수정 시트의 Figma 값. 시트 높이는 시안의 484에서 홈 인디케이터 34를 뺀 값이다.
/// 키보드가 올라오면 시스템이 키보드만큼 시트를 더 키우므로, 시안의 최대 710에서 키보드 336을 뺀 값을 쓴다.
private enum Layout {

    static let sheetHeight: CGFloat = 450
    static let editingSheetHeight: CGFloat = 374
    static let borderWidth: CGFloat = 1
}
