import SwiftUI

import CategoryFeature
import DesignSystem
import FeatureUtils
import FoundationExtension
import TransactionDomain

// MARK: - AddTransactionView

/// 내역추가 화면. 영수증 카드 안에서 한 줄씩 입력해 쌓고, 쌓은 줄을 한 번에 기록한다.
public struct AddTransactionView: View {

    /// 띄운 시트.
    enum Sheet: Identifiable {

        /// 카테고리 시트.
        case category

        /// 기록할 날짜를 고르는 시트.
        case date

        var id: Self { self }
    }

    /// 내역추가 상태.
    @State private var viewModel: AddTransactionViewModel

    /// 기록을 마쳤을 때 기록한 날짜(0시)를 받는다.
    private let onRecord: (Date) -> Void

    /// 띄운 시트. 없으면 `nil`이다.
    @State private var presentedSheet: Sheet?

    /// 나가기 확인을 띄웠는지.
    @State private var isShowingDiscardConfirmation = false

    /// 기록 실패를 알리고 있는지.
    @State private var isShowingRecordFailure = false

    /// 키보드를 받은 칸. 키보드가 없으면 `nil`이다.
    @FocusState private var focusedField: TransactionDraft.Step?

    /// 화면을 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    /// 내역추가 화면을 만든다. `onRecord`는 기록에 성공해 화면이 닫히기 직전에 한 번 불린다.
    public init(viewModel: AddTransactionViewModel, onRecord: @escaping (Date) -> Void) {
        self.onRecord = onRecord
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            self.receipt
                .padding(.horizontal, .s16)
                .padding(.bottom, .s16)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            self.bottomButtons
        }
        // 저장 중에 입력한 줄은 화면이 닫히면서 사라지므로 입력을 막는다.
        .disabled(self.viewModel.isRecording)
        .background(Color.bgSecondary.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        .task {
            await self.viewModel.loadFavoritesIfNeeded()
        }
        .sheet(item: self.$presentedSheet, onDismiss: self.focusAfterSheet, content: self.sheetContent)
        .dsAlert(
            isPresented: self.$isShowingDiscardConfirmation,
            title: "작성을 그만둘까요?",
            message: "지금까지 쓴 내용이 모두 지워져요",
            confirmTitle: "나가기",
            confirmVariant: .danger
        ) {
            self.isShowingDiscardConfirmation = false
            self.dismiss()
        }
        // TODO: 기록 실패 디자인이 나오면 그걸로 바꾸기
        .alert("내역을 기록하지 못했어요", isPresented: self.$isShowingRecordFailure) {
            Button("확인", role: .cancel) {}
        }
    }
}

// MARK: - 내비게이션 바

private extension AddTransactionView {

    /// 뒤로 가기, 기록할 날짜, 날짜 수정 버튼.
    @ToolbarContentBuilder
    var toolbarContent: some ToolbarContent {
        BackTitleToolbarItem(
            title: LedgerDateFormat.day(self.viewModel.recordDate),
            isBackDisabled: self.viewModel.isRecording
        ) {
            self.close()
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                self.presentedSheet = .date
            } label: {
                Text("날짜 수정")
                    .underline()
                    .fixedSize()
            }
            .buttonStyle(.dsText(.small))
            .disabled(self.viewModel.isRecording)
        }
        .dsGlassHidden()
    }

    /// 입력한 게 있으면 확인을 받고, 없으면 바로 닫는다.
    func close() {
        if self.viewModel.hasUnsavedInput {
            self.isShowingDiscardConfirmation = true
        } else {
            self.dismiss()
        }
    }
}

// MARK: - 영수증

private extension AddTransactionView {

    /// 입력 줄과 쌓아 둔 줄을 구역으로 나눈 영수증 카드.
    var receipt: some View {
        ReceiptCard {
            DraftInputRow(
                viewModel: self.viewModel,
                focusedField: self.$focusedField,
                onContentSubmit: self.proceedToAmount,
                onCategoryTap: { self.presentedSheet = .category }
            )
            // 줄을 쌓고 새 입력 줄이 되면 칸에 남은 글자도 비운다.
            .id(self.viewModel.currentDraft.id)
                .padding(.horizontal, .s20)
                .padding(.top, .s16)
                .padding(.bottom, .s4)

            if !self.viewModel.addedDrafts.isEmpty {
                self.addedDrafts
            }

            if self.viewModel.currentDraft.category == nil {
                self.favorites
            } else {
                self.recentTransactions
            }
        }
    }

    /// 쌓아 둔 줄들.
    var addedDrafts: some View {
        VStack(spacing: .s20) {
            ForEach(self.viewModel.addedDrafts) { draft in
                AddedDraftRow(draft: draft) {
                    self.viewModel.removeAddedDraft(id: draft.id)
                }
            }
        }
        .padding(.horizontal, .s20)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }
}

// MARK: - 즐겨찾기와 이전 내역

private extension AddTransactionView {

    /// 카테고리를 고르기 전에 보이는 즐겨찾기 구역.
    var favorites: some View {
        QuickChipSection(
            title: "즐겨찾기",
            count: self.viewModel.favoritesState?.value.map { "\($0.count)/\(FavoriteTransaction.maximumCount)" }
        ) {
            switch self.viewModel.favoritesState {
            case .loading, nil:
                LoadingNotice()
            case let .loaded(favorites) where favorites.isEmpty:
                self.emptyFavorites
            case let .loaded(favorites):
                FlowLayout(spacing: .s8) {
                    ForEach(favorites) { favorite in
                        QuickChip(category: favorite.category, content: favorite.content, amount: favorite.amount) {
                            self.addDraft(
                                category: favorite.category,
                                content: favorite.content,
                                amount: favorite.amount
                            )
                        }
                    }
                }

                if self.viewModel.addedDrafts.isEmpty {
                    self.favoriteNotice
                }
            case .failed:
                LoadFailureNotice(message: "즐겨찾기를 불러오지 못했어요") {
                    Task { await self.viewModel.loadFavoritesIfNeeded() }
                }
            }
        }
    }

    /// 즐겨찾기가 하나도 없을 때의 안내.
    var emptyFavorites: some View {
        VStack(spacing: .s16) {
            Image(character: .ok)
                .resizable()
                .scaledToFit()
                .padding(.s4)
                .frame(width: Layout.characterSize, height: Layout.characterSize)
                .accessibilityHidden(true)

            VStack(spacing: .s4) {
                Text("아직 즐겨찾기가 없어요")
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Text("마이에서 자주 쓰는 내역을 추가해 보세요")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, .s20)
    }

    /// 즐겨찾기를 어디서 고치는지 알리는 안내.
    var favoriteNotice: some View {
        HStack(spacing: .s2) {
            IconView(.infoFill, size: .s16)

            Text("즐겨찾기 편집은 마이페이지에서 가능해요")
                .typography(.caption2, weight: .medium)
        }
        .foregroundStyle(.textIconTertiary)
    }

    // TODO: 이전 내역이 없을 때와 불러오는 중의 디자인이 나오면 넣기. 지금은 구역을 숨긴다
    /// 카테고리를 고른 뒤에 보이는 그 카테고리의 이전 내역 구역. 보여 줄 게 없으면 구역째 숨긴다.
    @ViewBuilder
    var recentTransactions: some View {
        switch self.viewModel.recentTransactionsState {
        case let .loaded(transactions) where !transactions.isEmpty:
            QuickChipSection(title: "이전 내역") {
                FlowLayout(spacing: .s8) {
                    ForEach(transactions) { transaction in
                        QuickChip(
                            category: transaction.category,
                            content: transaction.content,
                            amount: transaction.amount
                        ) {
                            self.addDraft(
                                category: transaction.category,
                                content: transaction.content,
                                amount: transaction.amount
                            )
                        }
                    }
                }
            }
        case .failed:
            QuickChipSection(title: "이전 내역") {
                LoadFailureNotice(message: "이전 내역을 불러오지 못했어요") {
                    Task { await self.viewModel.loadRecentTransactionsIfNeeded() }
                }
            }
        case .loading, .loaded, nil:
            EmptyView()
        }
    }

    /// 누른 칩의 값으로 한 줄을 쌓고 키보드를 내린다.
    func addDraft(category: TransactionCategory, content: String, amount: Int) {
        self.viewModel.addDraft(category: category, content: content, amount: amount)
        self.focusedField = nil
    }
}

// MARK: - 하단 버튼

private extension AddTransactionView {

    /// 입력 줄에 입력 중이면 단계 버튼, 아니고 쌓아 둔 줄이 있으면 기록 버튼을 보인다.
    /// 쌓아 둔 줄이 있으면 카테고리만 고른 줄은 입력 중으로 보지 않는다. 더 쓰지 않고 바로 기록할 수 있게 한다.
    @ViewBuilder
    var bottomButtons: some View {
        let draft = self.viewModel.currentDraft
        let hasTyped = !draft.trimmedContent.isEmpty || draft.amount > 0

        Group {
            if draft.category != nil, hasTyped || self.viewModel.addedDrafts.isEmpty {
                self.stepButton(draft)
            } else if !self.viewModel.addedDrafts.isEmpty {
                self.recordButton
            }
        }
        .padding(.s16)
        // 칩이 많으면 버튼 뒤로 지나가므로 화면 배경색으로 흐리게 가린다.
        .background(
            LinearGradient(
                stops: [
                    .init(color: .bgSecondary.opacity(0), location: 0),
                    .init(color: .bgSecondary, location: Layout.bottomFadeEnd)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    /// 내용 단계면 "금액 입력하기", 금액 단계면 "추가하기".
    func stepButton(_ draft: TransactionDraft) -> some View {
        switch draft.step {
        case .content:
            Button("금액 입력하기", action: self.proceedToAmount)
                .buttonStyle(.ds(.primary))
                .disabled(!draft.canProceedToAmount)
        case .amount:
            Button("추가하기") {
                self.viewModel.addDraft()
                self.focusedField = nil
            }
            .buttonStyle(.ds(.primary))
            .disabled(!draft.isComplete)
        }
    }

    /// 금액 단계로 넘어가고 금액 칸에 키보드를 올린다. 내용이 비어 있으면 내용 칸에 머문다.
    func proceedToAmount() {
        self.viewModel.proceedToAmount()
        self.focusedField = self.viewModel.currentDraft.step
    }

    // TODO: 공유한 내역을 볼 수 있는 화면(채팅)이 생기면 "N개 공유하기"와 "공유하지 않고 기록하기"로 나누기.
    // 지금은 공유해도 볼 곳이 없어서 기록만 한다.
    /// 쌓아 둔 줄을 모두 기록하는 버튼. 예: "2개 기록하기".
    var recordButton: some View {
        Button("\(self.viewModel.addedDrafts.count)개 기록하기") {
            Task { await self.record() }
        }
        .buttonStyle(.ds(.primary))
    }

    /// 쌓아 둔 줄을 기록하고, 성공하면 토스트를 띄우고 닫는다.
    func record() async {
        do {
            guard try await self.viewModel.record() else {
                return
            }

            self.showToast("작성을 완료했어요")
            self.onRecord(self.viewModel.recordDate)
            self.dismiss()
        } catch {
            self.isShowingRecordFailure = true
        }
    }
}

// MARK: - 시트

private extension AddTransactionView {

    /// `sheet`에 맞는 시트.
    @ViewBuilder
    func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .category:
            SelectCategorySheet(
                viewModel: self.viewModel.makeSelectCategoryViewModel(self.viewModel.currentDraft.category)
            ) { category in
                Task { await self.viewModel.selectCategory(category) }
                self.presentedSheet = nil
            }
        case .date:
            DateWheelSheet(
                selectedDate: self.viewModel.recordDate,
                showsDay: true,
                onSelect: self.viewModel.selectDate
            )
        }
    }

    /// 시트가 닫힌 뒤 입력 줄의 단계에 맞는 칸에 키보드를 올린다. 카테고리가 없으면 올리지 않는다.
    func focusAfterSheet() {
        let draft = self.viewModel.currentDraft
        guard draft.category != nil else {
            return
        }

        self.focusedField = draft.step
    }
}

// MARK: - DraftInputRow

/// 맨 위 입력 줄. 카테고리 버튼, 내용 칸, 금액 칸.
private struct DraftInputRow: View {

    /// 내역추가 상태.
    let viewModel: AddTransactionViewModel

    /// 키보드를 받은 칸.
    var focusedField: FocusState<TransactionDraft.Step?>.Binding

    /// 내용 칸 키보드의 "다음"을 눌렀을 때 할 일.
    let onContentSubmit: () -> Void

    /// 카테고리 버튼을 눌렀을 때 할 일.
    let onCategoryTap: () -> Void

    /// 내용 칸에 보이는 글자. 입력할 때마다 받아들인 내용으로 다시 쓴다. 받지 않은 글자가 칸에 남지 않게 한다.
    @State private var contentText = ""

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    /// 입력 중인 줄.
    private var draft: TransactionDraft { self.viewModel.currentDraft }

    var body: some View {
        HStack(spacing: self.draft.category == nil ? .s8 : .s12) {
            Button(action: self.onCategoryTap) {
                CategoryIconBubble(self.draft.category.map { CategoryIcon(iconKey: $0.iconKey) })
                    .contentShape(Circle())
            }
            .buttonStyle(.dsPlain)
            .accessibilityLabel(self.draft.category?.name ?? "카테고리 선택")

            ZStack {
                TextField("내용을 입력해 주세요", text: self.$contentText)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .focused(self.focusedField, equals: .content)
                    .submitLabel(.next)
                    .onSubmit(self.onContentSubmit)
                    .onChange(of: self.contentText) { _, text in
                        self.viewModel.updateContent(text)
                        self.contentText = self.draft.content
                    }

                // 카테고리를 고르기 전엔 줄을 누르면 카테고리 시트를 연다.
                if self.draft.category == nil {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture(perform: self.onCategoryTap)
                }
            }

            if self.draft.category != nil {
                self.amountField
            }
        }
        .tint(.brand500)
    }

    /// 금액 칸. 내용 단계에선 회색 "0원"만 보인다.
    @ViewBuilder
    private var amountField: some View {
        switch self.draft.step {
        case .content:
            Text("0원")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconTertiary)
        case .amount:
            HStack(spacing: .s2) {
                HStack(spacing: 0) {
                    Text(self.draft.type.amountSign)
                    AmountTextField(
                        amount: Binding(
                            get: { self.draft.amount },
                            set: { self.viewModel.updateAmount($0) }
                        ),
                        maximumAmount: LedgerPolicy.maximumAmount
                    )
                    .focused(self.focusedField, equals: .amount)
                    // TODO: 이 줄의 최대 금액 안내 디자인이 나오면 토스트를 그걸로 바꾸기
                    .onChange(of: self.draft.hasReachedMaximumAmount) { _, hasReached in
                        if hasReached {
                            self.showToast(LedgerPolicy.maximumAmountMessage)
                        }
                    }
                }
                .fixedSize()

                Text("원")
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(self.draft.type.amountColor)
            // 입력 칸이 숫자 너비뿐이라, 부호와 "원"을 눌러도 키보드가 올라오게 한다.
            .contentShape(Rectangle())
            .onTapGesture { self.focusedField.wrappedValue = .amount }
        }
    }
}

// MARK: - AddedDraftRow

/// 쌓아 둔 줄 하나. 끝의 `×`로 지운다.
private struct AddedDraftRow: View {

    /// 쌓아 둔 줄.
    let draft: TransactionDraft

    /// `×`를 눌렀을 때 할 일.
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: .s12) {
            CategoryIconBubble(self.draft.category.map { CategoryIcon(iconKey: $0.iconKey) })

            Text(self.draft.trimmedContent)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(self.draft.type.amountSign)\(AmountFormat.number(self.draft.amount))원")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(self.draft.type.amountColor)

            Button(action: self.onRemove) {
                IconView(.close, size: .s16)
                    .foregroundStyle(.textIconTertiary)
                    .frame(width: Layout.removeButtonWidth, height: Layout.removeButtonHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.dsPlain)
            .accessibilityLabel("\(self.draft.trimmedContent) 삭제")
        }
    }
}

// MARK: - Layout

/// 내역추가 화면의 Figma 값.
private enum Layout {

    static let characterSize: CGFloat = 56
    static let bottomFadeEnd: CGFloat = 0.4

    static let removeButtonWidth: CGFloat = 24
    static let removeButtonHeight: CGFloat = 40
}
