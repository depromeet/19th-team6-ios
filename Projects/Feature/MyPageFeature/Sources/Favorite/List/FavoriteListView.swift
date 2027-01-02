import SwiftUI

import CategoryFeature
import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - FavoriteListView

/// 내 즐겨찾기 화면. 즐겨찾기를 지출과 수입으로 나눠 보여 주고, 추가와 수정 시트를 띄운다.
struct FavoriteListView: View {

    /// 띄울 수 있는 시트. 추가는 카테고리를 고른 뒤 입력 시트로 바뀐다.
    enum Sheet: Identifiable {

        /// 추가할 즐겨찾기의 카테고리를 고르는 시트.
        case selectCategory

        /// 고른 카테고리로 즐겨찾기를 추가하는 시트.
        case add(TransactionCategory)

        /// 즐겨찾기를 고치거나 지우는 시트.
        case edit(FavoriteTransaction)

        var id: String {
            switch self {
            case .selectCategory: "selectCategory"
            case .add: "add"
            case let .edit(favorite): "edit-\(favorite.id)"
            }
        }
    }

    /// 화면 상태.
    @State private var viewModel: FavoriteListViewModel

    /// 띄운 시트. 없으면 `nil`이다.
    @State private var presentedSheet: Sheet?

    /// 화면을 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    /// 내 즐겨찾기 화면을 만든다.
    init(viewModel: FavoriteListViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        self.content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.bgWt.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                BackTitleToolbarItem(title: "내 즐겨찾기") {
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

private extension FavoriteListView {

    /// 불러오기 전이면 목록 대신 안내를 보여 준다.
    @ViewBuilder
    var content: some View {
        switch self.viewModel.loadState {
        case .loading, nil:
            LoadingNotice()
        case .failed:
            LoadFailureNotice(message: "즐겨찾기를 불러오지 못했어요") {
                Task { await self.viewModel.loadIfNeeded() }
            }
        case let .loaded(favorites) where favorites.isEmpty:
            VStack(spacing: 0) {
                self.addSection
                self.emptyNotice
            }
        case .loaded:
            ScrollView {
                VStack(spacing: 0) {
                    self.addSection
                    self.list
                }
            }
        }
    }

    /// 저장한 개수와 추가 줄. 아래에 굵은 구분선이 있다.
    var addSection: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                ItemSectionHeader(
                    title: "즐겨찾기",
                    count: "\(self.viewModel.favorites.count)/\(FavoriteTransaction.maximumCount)"
                )
                AddItemRow(action: self.startAdding)
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s8)

            Rectangle()
                .fill(.bgPrimary)
                .frame(height: Space.s8.rawValue)
        }
    }

    /// 지출과 수입으로 나눈 목록. 한쪽이 비면 그 제목도 숨긴다.
    var list: some View {
        VStack(spacing: 0) {
            ForEach([TransactionType.expense, .income], id: \.self) { type in
                let favorites = self.viewModel.favorites(of: type)

                if !favorites.isEmpty {
                    ItemSectionHeader(title: type.title)

                    ForEach(favorites) { favorite in
                        self.row(favorite)
                    }
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
    }

    /// 즐겨찾기 한 줄. 누르면 수정 시트를 띄운다. 금액은 수입에만 부호를 붙인다.
    func row(_ favorite: FavoriteTransaction) -> some View {
        let type = favorite.category.type
        let sign = type == .income ? type.amountSign : ""

        return Button {
            self.presentedSheet = .edit(favorite)
        } label: {
            ItemRow(
                icon: CategoryIcon(iconKey: favorite.category.iconKey),
                title: favorite.content,
                amount: Text("\(sign)\(AmountFormat.number(favorite.amount))원").foregroundStyle(type.amountColor),
                showsChevron: true
            )
        }
        .buttonStyle(.dsPlain)
    }

    /// 즐겨찾기가 하나도 없을 때의 안내.
    var emptyNotice: some View {
        VStack(spacing: .s16) {
            Image(character: .ok)
                .resizable()
                .scaledToFit()
                .frame(width: Layout.characterSize, height: Layout.characterSize)
                .accessibilityHidden(true)

            VStack(spacing: .s4) {
                Text("아직 즐겨찾기가 없어요")
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Text("자주 쓰는 내역을 추가하면 바로 기록할 수 있어요")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
        }
        .padding(.bottom, Layout.emptyNoticeBottomInset)
        .frame(maxHeight: .infinity)
    }
}

// MARK: - 시트

private extension FavoriteListView {

    /// 카테고리 선택 시트부터 띄운다. 최대 개수까지 찼으면 안내만 한다.
    func startAdding() {
        guard !self.viewModel.isFull else {
            self.showToast("즐겨찾기는 최대 \(FavoriteTransaction.maximumCount)개까지 추가할 수 있어요")
            return
        }

        self.presentedSheet = .selectCategory
    }

    /// `sheet`에 맞는 시트.
    @ViewBuilder
    func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .selectCategory:
            SelectCategorySheet(viewModel: self.viewModel.makeSelectCategoryViewModel(nil)) { category in
                self.presentedSheet = .add(category)
            }
        case let .add(category):
            AddFavoriteSheet(viewModel: self.viewModel.makeAddFavoriteViewModel(category)) {
                Task { await self.viewModel.reload() }
            }
        case let .edit(favorite):
            EditFavoriteSheet(viewModel: self.viewModel.makeEditFavoriteViewModel(favorite)) {
                Task { await self.viewModel.reload() }
            }
        }
    }
}

// MARK: - Layout

/// 내 즐겨찾기 화면의 Figma 값. 안내는 남은 자리의 가운데보다 20 위에 있다.
private enum Layout {

    static let characterSize: CGFloat = 56
    static let emptyNoticeBottomInset: CGFloat = 40
}
