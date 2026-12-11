import SwiftUI

import DesignSystem
import TransactionDomain

// MARK: - CategorySheet

/// 내역추가의 카테고리 선택 바텀시트. 지출 / 수입 탭과 아이콘 그리드.
struct CategorySheet: View {

    let categories: [TransactionCategory]

    /// 처음 골라 둘 카테고리.
    let initialCategory: TransactionCategory?

    /// 이미 고른 카테고리를 바꾸는 중인지. 제목과 버튼 글자가 바뀐다.
    let isChanging: Bool

    let onSelect: (TransactionCategory) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var type: TransactionType = .expense

    @State private var selectedID: TransactionCategory.ID?

    @State private var toastMessage: String?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 4)

    var body: some View {
        VStack(spacing: .s20) {
            HStack(spacing: .s8) {
                Text(self.isChanging ? "카테고리 변경" : "카테고리 선택")
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Spacer()

                Button("편집") {
                    self.toastMessage = "준비 중이에요"
                }
                .buttonStyle(.dsText(.medium))

                IconButton(.close, size: .small, accessibilityLabel: "닫기") {
                    self.dismiss()
                }
            }

            SegmentedControl(selection: self.$type, options: [TransactionType.expense, .income], size: .large) {
                $0 == .expense ? "지출" : "수입"
            }

            LazyVGrid(columns: self.columns, spacing: Space.s16.rawValue) {
                ForEach(self.visibleCategories) { category in
                    self.cell(category)
                }

                self.addCell
            }
            .frame(maxHeight: .infinity, alignment: .top)

            Button(self.isChanging ? "변경하기" : "다음으로") {
                guard let category = self.categories.first(where: { $0.id == self.selectedID }) else {
                    return
                }

                self.onSelect(category)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.visibleCategories.contains { $0.id == self.selectedID })
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
        .presentationDetents([.height(560)])
        .presentationCornerRadius(24)
        .presentationDragIndicator(.hidden)
        .dsToast(self.$toastMessage)
        .onAppear {
            self.type = self.initialCategory?.type ?? .expense
            self.selectedID = self.initialCategory?.id
        }
    }

    /// 지금 탭의 카테고리. 기타는 항상 마지막.
    private var visibleCategories: [TransactionCategory] {
        let filtered = self.categories.filter { $0.type == self.type }
        return filtered.filter { $0.name != "기타" } + filtered.filter { $0.name == "기타" }
    }

    private func cell(_ category: TransactionCategory) -> some View {
        let isSelected = category.id == self.selectedID

        return Button {
            self.selectedID = category.id
        } label: {
            VStack(spacing: .s8) {
                IconView(CategoryIcon(iconKey: category.iconKey), size: .s28)
                    .frame(width: 56, height: 56)
                    .background(Circle().fill(isSelected ? Color.brand50 : Color.bgPrimary))
                    .overlay {
                        if isSelected {
                            Circle().strokeBorder(Color.brand500, lineWidth: 1.5)
                        }
                    }

                Text(category.name)
                    .typography(.caption1, weight: isSelected ? .semibold : .medium)
                    .foregroundStyle(isSelected ? Color.brand600 : Color.textIconSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPress)
    }

    private var addCell: some View {
        Button {
            self.toastMessage = "준비 중이에요"
        } label: {
            VStack(spacing: .s8) {
                IconView(.plus, size: .s24)
                    .foregroundStyle(.textIconTertiary)
                    .frame(width: 56, height: 56)
                    .overlay {
                        Circle().strokeBorder(Color.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    }

                Text("추가")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconTertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPress)
    }
}
