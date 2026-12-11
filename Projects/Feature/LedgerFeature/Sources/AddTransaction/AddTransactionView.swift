import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - AddTransactionView

/// 탭바 `+`로 여는 내역추가 화면. 여러 줄을 쌓아 한 번에 오늘 날짜로 기록한다.
public struct AddTransactionView: View {

    /// 입력칸.
    enum Field: Hashable {

        case content
        case amount
    }

    /// 아래 버튼 상태.
    private enum BottomAction {

        case goToAmount
        case commit
        case finish(count: Int)
        case none
    }

    @State private var viewModel: AddTransactionViewModel

    /// 기록을 마쳤을 때 저장한 내역 `id`를 넘긴다. 화면은 이 뒤에 스스로 닫힌다.
    private let onComplete: ([TransactionDomain.Transaction.ID]) -> Void

    @Environment(\.dismiss) private var dismiss

    @FocusState private var focusedField: Field?

    @State private var isShowingCategorySheet = false

    /// 카테고리 시트가 닫힌 뒤 옮겨 갈 입력칸.
    @State private var focusAfterCategorySheet: Field?

    @State private var isShowingExitAlert = false

    @State private var isShowingSaveAlert = false

    @State private var toastMessage: String?

    public init(viewModel: AddTransactionViewModel,
                onComplete: @escaping ([TransactionDomain.Transaction.ID]) -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(spacing: 0) {
            self.header

            ScrollView {
                ReceiptCard {
                    self.inputSection
                    self.favoritesSection
                }
                .padding(.horizontal, .s16)
                .padding(.top, .s8)
                .padding(.bottom, .s24)
            }
            .scrollDismissesKeyboard(.never)
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            self.bottomButtons
        }
        .sheet(isPresented: self.$isShowingCategorySheet, onDismiss: {
            if let field = self.focusAfterCategorySheet {
                self.focusAfterCategorySheet = nil
                self.focusedField = field
            }
        }) {
            CategorySheet(
                categories: self.viewModel.categories,
                initialCategory: self.viewModel.draft.category,
                isChanging: self.viewModel.draft.category != nil
            ) { category in
                self.viewModel.draft.category = category
                self.focusAfterCategorySheet = self.viewModel.draft.content.isEmpty ? .content : .amount
            }
            .presentationBackground(.bgWt)
        }
        .alert("아직 기록을 완료하지 않았어요", isPresented: self.$isShowingExitAlert) {
            Button("나가기", role: .destructive) {
                self.dismiss()
            }
            Button("계속 작성하기", role: .cancel) {}
        } message: {
            Text("지금 나가면 입력한 내역이 사라져요")
        }
        .alert("\(self.viewModel.entries.count)개 내역을 기록할까요?", isPresented: self.$isShowingSaveAlert) {
            Button("취소", role: .cancel) {}
            Button("기록하기") {
                self.save()
            }
        } message: {
            Text("친구들에게 공유하지 않고 가계부에만 기록해요")
        }
        .dsToast(self.$toastMessage, bottomPadding: 136)
        // 빈 줄을 처음 누르면 카테고리부터 고르게 한다.
        .onChange(of: self.focusedField) { _, field in
            if field == .content, self.viewModel.draft.category == nil, self.viewModel.draft.content.isEmpty {
                self.openCategorySheet()
            }
        }
        .task {
            await self.viewModel.load()
        }
    }

    // MARK: 머리

    private var header: some View {
        HStack(spacing: .s4) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                if self.viewModel.hasInput {
                    self.focusedField = nil
                    self.isShowingExitAlert = true
                } else {
                    self.dismiss()
                }
            }

            Text(self.title)
                .typography(.body1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()
        }
        .padding(.horizontal, .s4)
        .frame(height: 56)
    }

    /// 오늘 날짜. 예: "12월 9일 (수)".
    private var title: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일 (E)"
        return formatter.string(from: Date())
    }

    // MARK: 입력 카드

    private var inputSection: some View {
        VStack(spacing: 0) {
            self.draftRow

            if !self.viewModel.entries.isEmpty {
                DashedDivider()
                    .padding(.horizontal, .s16)

                VStack(spacing: .s12) {
                    ForEach(self.viewModel.entries) { entry in
                        self.entryRow(entry)
                    }
                }
                .padding(.s16)
            }
        }
        .animation(.easeOut(duration: 0.2), value: self.viewModel.entries)
    }

    private var draftRow: some View {
        let draft = self.viewModel.draft

        return HStack(spacing: .s12) {
            Button {
                self.openCategorySheet()
            } label: {
                self.categoryBubble(draft.category)
            }
            .buttonStyle(.dsPress)
            .accessibilityLabel("카테고리 고르기")

            TextField(
                "",
                text: self.$viewModel.draft.content,
                prompt: Text("내용을 입력해주세요").foregroundStyle(Color.textIconTertiary)
            )
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconPrimaryBk)
            .focused(self.$focusedField, equals: .content)
            .submitLabel(.next)
            .onSubmit {
                self.focusedField = .amount
            }
            .onChange(of: self.viewModel.draft.content) { _, content in
                if content.count > 20 {
                    self.viewModel.draft.content = String(content.prefix(20))
                }
            }

            if !draft.content.isEmpty || draft.amount > 0 {
                self.amountField(draft)
            }
        }
        .padding(.s16)
        .contentShape(Rectangle())
        .onTapGesture {
            if self.viewModel.draft.category == nil {
                self.openCategorySheet()
            } else {
                self.focusedField = .content
            }
        }
    }

    private func amountField(_ draft: AddTransactionEntry) -> some View {
        let hasAmount = draft.amount > 0

        return HStack(spacing: 0) {
            // 키패드 입력은 보이지 않는 칸이 숫자만 받고, 화면에는 쉼표를 넣은 글자를 그린다.
            TextField("", text: self.amountText)
                .keyboardType(.numberPad)
                .focused(self.$focusedField, equals: .amount)
                .frame(width: 1)
                .opacity(0.01)

            Text(hasAmount ? "\(draft.type == .income ? "+" : "-")\(AmountFormat.number(draft.amount))" : "0")

            if self.focusedField == .amount {
                Capsule()
                    .fill(Color.brand500)
                    .frame(width: 2, height: 20)
                    .padding(.horizontal, 1)
            }

            Text("원")
        }
        .typography(.body3, weight: .semibold)
        .foregroundStyle(hasAmount ? Color.textIconPrimaryBk : Color.textIconTertiary)
        .contentShape(Rectangle())
        .onTapGesture {
            self.focusedField = .amount
        }
    }

    /// 금액 입력칸 글자. 숫자만 받아 상한에서 자른다.
    private var amountText: Binding<String> {
        Binding {
            self.viewModel.draft.amount == 0 ? "" : String(self.viewModel.draft.amount)
        } set: { text in
            let digits = text.filter(\.isNumber).prefix(9)
            let amount = Int(digits) ?? 0
            self.viewModel.draft.amount = min(amount, AddTransactionViewModel.maximumAmount)
        }
    }

    private func entryRow(_ entry: AddTransactionEntry) -> some View {
        HStack(spacing: .s12) {
            self.categoryBubble(entry.category)

            Text(entry.content)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)

            Spacer()

            Text("\(entry.type == .income ? "+" : "-")\(AmountFormat.number(entry.amount))원")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Button {
                self.viewModel.remove(entry)
            } label: {
                IconView(.close, size: .s16)
                    .foregroundStyle(.textIconTertiary)
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.dsPress)
            .accessibilityLabel("\(entry.content) 지우기")
        }
    }

    private func categoryBubble(_ category: TransactionCategory?) -> some View {
        Group {
            if let category {
                IconView(CategoryIcon(iconKey: category.iconKey), size: .s24)
            } else {
                IconView(.more, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
        }
        .frame(width: 40, height: 40)
        .background(RoundedRectangle(cornerRadius: .r12).fill(.bgPrimary))
    }

    // MARK: 즐겨찾기

    private var favoritesSection: some View {
        let isFiltering = self.viewModel.isFilteringFavorites

        return VStack(alignment: .leading, spacing: .s12) {
            HStack(spacing: .s4) {
                Text("즐겨찾기")
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconSecondary)

                if !isFiltering {
                    Text("\(self.viewModel.favorites.count)/\(AddTransactionViewModel.favoriteLimit)")
                        .typography(.caption1, weight: .medium)
                        .foregroundStyle(.textIconTertiary)
                }

                Spacer()

                if !isFiltering {
                    Button("편집") {
                        self.toastMessage = "준비 중이에요"
                    }
                    .buttonStyle(.dsText(.small))
                }
            }
            .frame(minHeight: 24)

            ChipFlowLayout(spacing: .s8) {
                ForEach(self.viewModel.visibleFavorites) { favorite in
                    self.favoriteChip(favorite)
                }

                if !isFiltering {
                    self.addFavoriteChip
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s12)
        .padding(.bottom, .s16)
        .animation(.easeOut(duration: 0.15), value: self.viewModel.visibleFavorites.map(\.id))
    }

    private func favoriteChip(_ favorite: FavoriteTransaction) -> some View {
        Button {
            self.viewModel.apply(favorite)
            self.focusedField = .amount
        } label: {
            HStack(spacing: .s6) {
                IconView(CategoryIcon(iconKey: favorite.category.iconKey), size: .s16)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(.bgWt))

                Text(favorite.content)
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Text(AmountFormat.number(favorite.amount))
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            .padding(.leading, .s4)
            .padding(.trailing, .s12)
            .padding(.vertical, .s4)
            .background(Capsule().fill(.bgPrimary))
            .contentShape(Capsule())
        }
        .buttonStyle(.dsPress)
    }

    private var addFavoriteChip: some View {
        Button {
            self.toastMessage = "준비 중이에요"
        } label: {
            HStack(spacing: .s4) {
                IconView(.plus, size: .s16)
                Text("추가")
                    .typography(.caption1, weight: .medium)
            }
            .foregroundStyle(.textIconSecondary)
            .padding(.horizontal, .s12)
            .frame(height: 36)
            .background(Capsule().strokeBorder(Color.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
            .contentShape(Capsule())
        }
        .buttonStyle(.dsPress)
    }

    // MARK: 아래 버튼

    private var bottomAction: BottomAction {
        let draft = self.viewModel.draft

        switch self.focusedField {
        case .amount:
            // 내용이 빈 채로 가격 칸에 포커스가 남아도 쌓인 줄이 있으면 공유 버튼을 보여 준다.
            if draft.content.trimmingCharacters(in: .whitespaces).isEmpty, !self.viewModel.entries.isEmpty {
                return .finish(count: self.viewModel.entries.count)
            }
            return .commit
        case .content:
            return .goToAmount
        case nil:
            if !draft.content.isEmpty {
                return draft.amount > 0 ? .commit : .goToAmount
            }

            return self.viewModel.entries.isEmpty ? .none : .finish(count: self.viewModel.entries.count)
        }
    }

    private var bottomButtons: some View {
        VStack(spacing: .s8) {
            switch self.bottomAction {
            case .goToAmount:
                Button("가격 입력하기") {
                    self.focusedField = .amount
                }
                .buttonStyle(.ds(.primary))
                .disabled(self.viewModel.draft.content.trimmingCharacters(in: .whitespaces).isEmpty)

            case .commit:
                Button("1개 추가하기") {
                    self.viewModel.commitDraft()
                    self.focusedField = nil
                }
                .buttonStyle(.ds(.primary))
                .disabled(!self.viewModel.draft.isComplete)

            case let .finish(count):
                Button("공유하지 않고 기록하기") {
                    self.focusedField = nil
                    self.isShowingSaveAlert = true
                }
                .buttonStyle(.dsText(.medium))
                .disabled(self.viewModel.isSaving)

                Button("\(count)개 공유하기") {
                    self.toastMessage = "준비 중이에요"
                }
                .buttonStyle(.ds(.primary))

            case .none:
                EmptyView()
            }
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s8)
    }

    // MARK: 동작

    private func openCategorySheet() {
        self.focusedField = nil
        self.isShowingCategorySheet = true
    }

    private func save() {
        Task {
            let ids = await self.viewModel.save()
            self.onComplete(ids)
            self.dismiss()
        }
    }
}

// MARK: - ChipFlowLayout

/// 칩을 왼쪽부터 채우고, 줄이 넘치면 다음 줄로 내린다.
struct ChipFlowLayout: Layout {

    var spacing: CGFloat

    init(spacing: Space) {
        self.spacing = spacing.rawValue
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = self.rows(maxWidth: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height } + CGFloat(max(rows.count - 1, 0)) * self.spacing
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in self.rows(maxWidth: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: .unspecified)
                x += size.width + self.spacing
            }
            y += row.height + self.spacing
        }
    }

    private func rows(maxWidth: CGFloat, subviews: Subviews) -> [(indices: [Int], width: CGFloat, height: CGFloat)] {
        var rows: [(indices: [Int], width: CGFloat, height: CGFloat)] = []
        var current: (indices: [Int], width: CGFloat, height: CGFloat) = ([], 0, 0)

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let nextWidth = current.indices.isEmpty ? size.width : current.width + self.spacing + size.width

            if nextWidth > maxWidth, !current.indices.isEmpty {
                rows.append(current)
                current = ([index], size.width, size.height)
            } else {
                current = (current.indices + [index], nextWidth, max(current.height, size.height))
            }
        }

        if !current.indices.isEmpty {
            rows.append(current)
        }

        return rows
    }
}
