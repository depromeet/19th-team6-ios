import SwiftUI

import CategoryFeature
import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - CategoryListView

/// 내 카테고리 화면. 추가한 카테고리와 기본 카테고리를 나눠 보여 주고, 추가와 수정 시트를 띄운다.
struct CategoryListView: View {

    /// 띄울 수 있는 시트. 추가는 보고 있는 종류에 한다.
    enum Sheet: Identifiable {

        /// 카테고리를 추가하는 시트.
        case add

        /// 추가한 카테고리를 고치거나 지우는 시트.
        case edit(TransactionCategory)

        var id: String {
            switch self {
            case .add: "add"
            case let .edit(category): "edit-\(category.id)"
            }
        }
    }

    /// 화면 상태.
    @State private var viewModel: CategoryListViewModel

    /// 띄운 시트. 없으면 `nil`이다.
    @State private var presentedSheet: Sheet?

    /// 화면을 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 내 카테고리 화면을 만든다.
    init(viewModel: CategoryListViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            self.typeTabs
            self.content
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.bgWt.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            BackTitleToolbarItem(title: "내 카테고리") {
                self.dismiss()
            }
        }
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .sheet(item: self.$presentedSheet, content: self.sheetContent)
    }
}

// MARK: - 화면 조각

private extension CategoryListView {

    /// 지출과 수입을 바꾸는 탭.
    var typeTabs: some View {
        UnderlineTabs(
            selection: Binding(
                get: { self.viewModel.selectedType },
                set: { self.viewModel.selectType($0) }
            ),
            options: [TransactionType.expense, .income]
        ) { type in
            switch type {
            case .expense: "지출"
            case .income: "수입"
            }
        }
    }

    /// 탭 아래 내용. 불러오기 전이면 목록 대신 안내를 보여 준다.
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
            self.list
        }
    }

    /// 추가 줄과 카테고리 목록.
    var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                AddItemRow {
                    self.presentedSheet = .add
                }
                .padding(.horizontal, .s16)
                .padding(.vertical, .s8)

                Rectangle()
                    .fill(.bgPrimary)
                    .frame(height: Space.s8.rawValue)

                if !self.viewModel.customCategories.isEmpty {
                    self.section("추가한 카테고리") {
                        ForEach(self.viewModel.customCategories) { category in
                            self.customRow(category)
                        }
                    }
                }

                self.section("기본 카테고리") {
                    ForEach(self.viewModel.defaultCategories) { category in
                        ItemRow(icon: CategoryIcon(iconKey: category.iconKey), title: category.name)
                    }
                }
            }
        }
    }

    /// 사용자가 추가한 카테고리 한 줄. 누르면 수정 시트를 띄운다.
    func customRow(_ category: TransactionCategory) -> some View {
        Button {
            self.presentedSheet = .edit(category)
        } label: {
            ItemRow(icon: CategoryIcon(iconKey: category.iconKey), title: category.name, showsChevron: true)
        }
        .buttonStyle(.dsPlain)
    }

    /// 제목이 붙은 묶음.
    func section(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ItemSectionHeader(title: title)
            rows()
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
    }
}

// MARK: - 시트

private extension CategoryListView {

    /// `sheet`에 맞는 시트.
    @ViewBuilder
    func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .add:
            AddCategorySheet(viewModel: self.viewModel.makeAddCategoryViewModel(self.viewModel.selectedType)) {
                Task { await self.viewModel.reload() }
            }
        case let .edit(category):
            EditCategorySheet(viewModel: self.viewModel.makeEditCategoryViewModel(category)) {
                Task { await self.viewModel.reload() }
            }
        }
    }
}
