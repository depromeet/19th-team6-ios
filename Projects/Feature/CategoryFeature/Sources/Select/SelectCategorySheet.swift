import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - SelectCategorySheet

/// 카테고리를 고르는 바텀시트. 지출과 수입을 바꿔 가며 고르고, 없는 카테고리는 여기서 바로 추가한다.
/// 수정과 삭제는 마이의 내 카테고리에서만 한다. 고른 뒤 시트를 닫는 일은 띄운 쪽이 한다.
public struct SelectCategorySheet: View {

    /// 시트 상태.
    @State private var viewModel: SelectCategoryViewModel

    /// "다음으로"나 "변경하기"를 눌렀을 때 고른 카테고리를 받는다.
    private let onSelect: (TransactionCategory) -> Void

    /// 추가 시트를 띄웠는지.
    @State private var isShowingAddSheet = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 선택 시트를 만든다. `onSelect`에서 시트를 닫거나 다음 시트로 바꾼다.
    public init(viewModel: SelectCategoryViewModel, onSelect: @escaping (TransactionCategory) -> Void) {
        self.onSelect = onSelect
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        VStack(spacing: .s24) {
            DSSheetHeader(title: self.viewModel.isChanging ? "카테고리 변경" : "카테고리 선택") {
                self.dismiss()
            }

            self.typeToggle

            self.content
                .frame(maxHeight: .infinity, alignment: .top)

            Button(self.viewModel.isChanging ? "변경하기" : "다음으로") {
                guard let category = self.viewModel.selectedCategory else {
                    return
                }

                self.onSelect(category)
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.viewModel.selectedCategory == nil)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s6)
        .presentationDetents([.height(self.sheetHeight)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .sheet(isPresented: self.$isShowingAddSheet) {
            AddCategorySheet(viewModel: self.viewModel.makeAddCategoryViewModel(self.viewModel.selectedType)) {
                Task { await self.viewModel.reload() }
            }
        }
        .toastStack(self.$toasts)
        // 추가 시트가 닫히며 띄우는 토스트를 이 시트 위에 보인다.
        .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
            toasts.wrappedValue.append(ToastItem(message: message))
        })
    }

    /// 시트 높이. 세 줄까지는 그대로이고, 한 줄 늘 때마다 커지다가 최대 높이에서 멈춘다.
    private var sheetHeight: CGFloat {
        // 마지막에 "추가" 칸이 하나 더 있다.
        let cellCount = self.viewModel.maximumCategoryCount + 1
        let rowCount = (cellCount + Layout.columnCount - 1) / Layout.columnCount
        let extraRowCount = max(0, rowCount - Layout.minimumRowCount)

        return min(
            Layout.minimumSheetHeight + CGFloat(extraRowCount) * Layout.rowHeight,
            Layout.maximumSheetHeight
        )
    }
}

// MARK: - 화면 조각

private extension SelectCategorySheet {

    /// 지출과 수입을 바꾸는 토글.
    var typeToggle: some View {
        SegmentedControl(
            selection: Binding(
                get: { self.viewModel.selectedType },
                set: { self.viewModel.selectType($0) }
            ),
            options: [TransactionType.expense, .income],
            size: .large,
            title: \.title
        )
    }

    /// 토글 아래 내용. 불러오기 전이면 그리드 대신 안내를 보여 준다.
    @ViewBuilder
    var content: some View {
        switch self.viewModel.loadState {
        case .loading, nil:
            LoadingNotice()
        case .failed:
            LoadFailureNotice(message: "카테고리를 불러오지 못했어요") {
                Task { await self.viewModel.loadIfNeeded() }
            }
        case .loaded:
            self.grid
        }
    }

    /// 카테고리 4열 그리드. 시트가 최대 높이가 되면 이 영역만 스크롤된다.
    var grid: some View {
        ScrollView {
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: Space.s8.rawValue),
                    count: Layout.columnCount
                ),
                spacing: Space.s16.rawValue
            ) {
                ForEach(self.viewModel.visibleCategories) { category in
                    self.categoryCell(category)
                }

                self.addCell
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeFade()
    }

    /// 카테고리 하나. 고른 칸은 초록 테두리와 초록 글자다.
    func categoryCell(_ category: TransactionCategory) -> some View {
        let isSelected = category.id == self.viewModel.selectedCategory?.id

        return Button {
            self.viewModel.selectCategory(category)
        } label: {
            self.cell(title: category.name, weight: isSelected ? .semibold : .medium) {
                IconView(CategoryIcon(iconKey: category.iconKey), size: .s32)
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .background(.bgPrimary, in: .circle)
                    .overlay {
                        if isSelected {
                            Circle().strokeBorder(.brand500, lineWidth: Layout.borderWidth)
                        }
                    }
            }
            .foregroundStyle(isSelected ? .brand700 : .textIconSecondary)
        }
        .buttonStyle(.dsPlain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 보고 있는 종류에 카테고리를 추가하는 칸.
    var addCell: some View {
        Button {
            self.isShowingAddSheet = true
        } label: {
            self.cell(title: "추가", weight: .medium) {
                IconView(.plus, size: .s32)
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .overlay {
                        Circle().strokeBorder(
                            .borderDefault,
                            style: StrokeStyle(lineWidth: Layout.borderWidth, dash: Layout.addBorderDash)
                        )
                    }
            }
            .foregroundStyle(.textIconTertiary)
        }
        .buttonStyle(.dsPlain)
        .accessibilityLabel("카테고리 추가")
    }

    /// 동그라미 아래에 이름이 있는 칸.
    func cell(title: String, weight: FontWeight, @ViewBuilder bubble: () -> some View) -> some View {
        VStack(spacing: .s8) {
            bubble()

            Text(title)
                .typography(.caption1, weight: weight)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

// MARK: - Layout

/// 선택 시트의 Figma 값. 시트 높이는 시안의 552와 710에서 홈 인디케이터 34를 뺀 값이다.
private enum Layout {

    static let minimumSheetHeight: CGFloat = 518
    static let maximumSheetHeight: CGFloat = 676

    static let columnCount = 4
    static let minimumRowCount = 3
    static let rowHeight: CGFloat = 100

    static let iconBubbleSize: CGFloat = 56
    static let borderWidth: CGFloat = 1.5
    static let addBorderDash: [CGFloat] = [4, 3]
}
