import SwiftUI

import DesignSystem

// MARK: - CategoryForm

/// 추가 시트와 수정 시트에서 같은 부분. 제목, 이름 칸, 아이콘 그리드를 그리고, 아래쪽 버튼은 시트가 넣는다.
struct CategoryForm<Buttons: View>: View {

    /// 시트 제목. 예: "지출 카테고리 추가".
    let title: String

    /// 입력 중인 이름과 아이콘.
    @Binding var draft: CategoryDraft

    /// 서버에 보내는 중인지. 그동안은 입력하거나 시트를 내릴 수 없다.
    let isSubmitting: Bool

    /// 이름 칸이 키보드를 받았는지.
    var isNameFocused: FocusState<Bool>.Binding

    /// 아래쪽 버튼.
    @ViewBuilder let buttons: Buttons

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: .s24) {
            DSSheetHeader(title: self.title) {
                self.dismiss()
            }

            self.nameRow
            self.iconPicker
            self.buttons
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, self.isNameFocused.wrappedValue ? .s16 : .s6)
        .disabled(self.isSubmitting)
        .presentationDetents([.height(Layout.sheetHeight)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
        .interactiveDismissDisabled(self.isSubmitting)
    }

    /// 고른 아이콘 미리보기와 이름 칸. 시안에 글자 수가 없어 숨긴다.
    private var nameRow: some View {
        HStack(spacing: .s12) {
            IconView(CategoryIcon(iconKey: self.draft.iconKey), size: .s32)
                .frame(width: Layout.previewSize, height: Layout.previewSize)
                .background(.bgPrimary, in: .circle)
                .accessibilityHidden(true)

            InputTextField(
                "이름을 입력해 주세요",
                text: self.$draft.name,
                limit: CategoryPolicy.maximumNameLength,
                showsCount: false
            )
            .focused(self.isNameFocused)
            .submitLabel(.done)
        }
    }

    /// 아이콘 6열 그리드. 키보드가 올라와 자리가 좁아지면 이 영역만 스크롤된다.
    private var iconPicker: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .s12) {
                Text("아이콘")
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: Space.s8.rawValue), count: 6),
                    spacing: Space.s8.rawValue
                ) {
                    ForEach(CategoryIcon.selectable, id: \.self) { icon in
                        self.iconCell(icon)
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeFade()
    }

    /// 아이콘 하나. 고른 아이콘은 초록 테두리를 두른다.
    private func iconCell(_ icon: CategoryIcon) -> some View {
        let isSelected = icon.iconKey == self.draft.iconKey

        return Button {
            self.draft.iconKey = icon.iconKey
        } label: {
            Circle()
                .fill(.bgPrimary)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    IconView(icon, size: .s32)
                }
                .overlay {
                    if isSelected {
                        Circle().strokeBorder(.brand500, lineWidth: Layout.selectionLineWidth)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.dsPlain)
        .accessibilityLabel(icon.accessibilityName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Layout

/// 추가 시트와 수정 시트의 Figma 값. 시트 높이는 시안의 710에서 홈 인디케이터 34를 뺀 값이다.
private enum Layout {

    static let sheetHeight: CGFloat = 676
    static let previewSize: CGFloat = 56
    static let selectionLineWidth: CGFloat = 1.5
}
