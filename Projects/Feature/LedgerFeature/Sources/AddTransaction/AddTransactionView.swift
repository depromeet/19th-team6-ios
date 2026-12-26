import SwiftUI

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

    /// 입력 줄에서 키보드를 받는 칸.
    enum Field {

        /// 내용 칸.
        case content

        /// 금액 칸.
        case amount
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
    @FocusState private var focusedField: Field?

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
        .background(Color.bgSecondary.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        // 하나는 꼭 입력하는 화면이라, 들어오면 첫 단계인 카테고리 선택부터 연다.
        .task {
            self.showCategorySheet()
        }
        .sheet(item: self.$presentedSheet, onDismiss: self.focusAfterSheet, content: self.sheetContent)
        .alert("아직 기록을 완료하지 않았어요", isPresented: self.$isShowingDiscardConfirmation) {
            Button("나가기", role: .destructive) {
                self.dismiss()
            }
            Button("계속 작성하기", role: .cancel) {}
        } message: {
            Text("지금 나가면 입력한 내역이 사라져요")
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
        ToolbarItem(placement: .topBarLeading) {
            HStack(spacing: .s4) {
                IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기") {
                    self.close()
                }
                .disabled(self.viewModel.isRecording)

                Text(self.recordDateTitle)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .fixedSize()
            }
        }
        .dsGlassHidden()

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

    /// 기록할 날짜 제목. 예: 2026년 11월 20일 → "11월 20일 (금)".
    var recordDateTitle: String {
        let calendar = Calendar.gregorian
        let date = self.viewModel.recordDate
        let weekday = MonthGrid.weekdaySymbols[calendar.component(.weekday, from: date) - 1]
        return "\(calendar.component(.month, from: date))월 \(calendar.component(.day, from: date))일 (\(weekday))"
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
                draft: self.viewModel.currentDraft,
                onContentInput: { text in
                    self.viewModel.updateContent(text)
                    return self.viewModel.currentDraft.content
                },
                onAmountInput: { text in
                    if self.viewModel.updateAmount(text: text) {
                        self.showToast("최대 \(AmountFormat.number(LedgerPolicy.maximumAmount))원까지 입력할 수 있어요")
                    }
                    return self.viewModel.currentDraft.amount
                },
                focusedField: self.$focusedField,
                onContentSubmit: self.proceedToAmount,
                onCategoryTap: self.showCategorySheet
            )
            // 줄을 쌓고 새 입력 줄이 되면 칸에 남은 글자도 비운다.
            .id(self.viewModel.currentDraft.id)
                .padding(.horizontal, .s20)
                .padding(.top, .s16)
                .padding(.bottom, .s4)

            if !self.viewModel.addedDrafts.isEmpty {
                self.addedDrafts
            }

            // TODO: 즐겨찾기와 이전 소비내역을 연결하면 맨 아래 구역으로 칩 목록 넣기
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

// MARK: - 하단 버튼

private extension AddTransactionView {

    /// 입력 줄에 입력 중이면 단계 버튼, 아니고 쌓아 둔 줄이 있으면 기록 버튼을 보인다.
    @ViewBuilder
    var bottomButtons: some View {
        let draft = self.viewModel.currentDraft

        Group {
            if draft.category != nil {
                self.stepButton(draft)
                    .padding(.vertical, .s16)
            } else if !self.viewModel.addedDrafts.isEmpty {
                self.recordButtons
                    .padding(.top, .s24)
                    .padding(.bottom, .s8)
            }
        }
        .padding(.horizontal, .s16)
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

    /// 금액 단계로 넘어가고 금액 칸에 키보드를 올린다. 내용이 비어 있으면 그대로 둔다.
    func proceedToAmount() {
        self.viewModel.proceedToAmount()

        if self.viewModel.currentDraft.step == .amount {
            self.focusedField = .amount
        }
    }

    /// "공유하지 않고 기록하기"와 "N개 공유하기".
    var recordButtons: some View {
        VStack(spacing: .s12) {
            Button("공유하지 않고 기록하기") {
                Task { await self.record() }
            }
            .buttonStyle(.dsText(.small))

            // TODO: 그룹에 공유 시트가 생기면 연결하기
            Button("\(self.viewModel.addedDrafts.count)개 공유하기") {}
                .buttonStyle(.ds(.primary))
                .disabled(true)
        }
        .disabled(!self.viewModel.canRecord)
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
            CategorySheet(
                loadState: self.viewModel.categoriesLoadState,
                selectedCategory: self.viewModel.currentDraft.category,
                isChangeMode: self.viewModel.currentDraft.step == .amount,
                onRetry: { Task { await self.viewModel.loadIfNeeded() } },
                onSelect: self.viewModel.selectCategory
            )
        case .date:
            DateWheelSheet(
                selectedDate: self.viewModel.recordDate,
                showsDay: true,
                onSelect: self.viewModel.selectDate
            )
        }
    }

    /// 카테고리 시트를 띄운다. 카테고리를 불러오지 못했으면 여기서 다시 불러온다.
    func showCategorySheet() {
        self.presentedSheet = .category
        Task { await self.viewModel.loadIfNeeded() }
    }

    /// 시트가 닫힌 뒤 입력 줄의 단계에 맞는 칸에 키보드를 올린다. 카테고리가 없으면 올리지 않는다.
    func focusAfterSheet() {
        let draft = self.viewModel.currentDraft
        guard draft.category != nil else {
            return
        }

        self.focusedField = draft.step == .content ? .content : .amount
    }
}

// MARK: - DraftInputRow

/// 맨 위 입력 줄. 카테고리 버튼, 내용 칸, 금액 칸.
private struct DraftInputRow: View {

    /// 입력 중인 줄.
    let draft: TransactionDraft

    /// 내용 칸에 입력한 글자를 넘기고, 받아들인 뒤의 내용을 돌려받는다.
    let onContentInput: (String) -> String

    /// 금액 칸에 입력한 글자를 넘기고, 받아들인 뒤의 금액을 돌려받는다.
    let onAmountInput: (String) -> Int

    /// 키보드를 받은 칸.
    var focusedField: FocusState<AddTransactionView.Field?>.Binding

    /// 내용 칸 키보드의 "다음"을 눌렀을 때 할 일.
    let onContentSubmit: () -> Void

    /// 카테고리 버튼을 눌렀을 때 할 일.
    let onCategoryTap: () -> Void

    /// 내용 칸에 보이는 글자. 입력할 때마다 받아들인 내용으로 다시 쓴다. 받지 않은 글자가 칸에 남지 않게 한다.
    @State private var contentText = ""

    /// 금액 칸에 보이는 글자. 입력할 때마다 받아들인 금액을 쉼표 넣은 숫자로 다시 쓴다.
    @State private var amountText = ""

    var body: some View {
        HStack(spacing: self.draft.category == nil ? .s8 : .s12) {
            Button(action: self.onCategoryTap) {
                self.categoryIcon
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .background(Circle().fill(.bgPrimary))
                    .contentShape(Circle())
            }
            .buttonStyle(.dsPlain)
            .accessibilityLabel(self.draft.category?.name ?? "카테고리 선택")

            ZStack {
                TextField("내용을 입력해주세요", text: self.$contentText)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .focused(self.focusedField, equals: .content)
                    .submitLabel(.next)
                    .onSubmit(self.onContentSubmit)
                    .onChange(of: self.contentText) { _, text in
                        self.contentText = self.onContentInput(text)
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

    /// 고른 카테고리 아이콘. 고르기 전엔 회색 더보기 아이콘이다.
    @ViewBuilder
    private var categoryIcon: some View {
        if let category = self.draft.category {
            IconView(CategoryIcon(iconKey: category.iconKey), size: .s24)
        } else {
            IconView(.more, size: .s24)
                .rotationEffect(.degrees(90))
                .foregroundStyle(.textIconTertiary)
        }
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
                    TextField("0", text: self.$amountText)
                        .keyboardType(.numberPad)
                        .focused(self.focusedField, equals: .amount)
                        .onAppear {
                            self.amountText = Self.amountText(self.draft.amount)
                        }
                        .onChange(of: self.amountText) { _, text in
                            self.amountText = Self.amountText(self.onAmountInput(text))
                        }
                }
                .fixedSize()

                Text("원")
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(self.draft.type.amountColor)
        }
    }

    /// 금액 칸에 보일 글자. 예: `4500` → `"4,500"`, `0` → `""`.
    private static func amountText(_ amount: Int) -> String {
        amount == 0 ? "" : AmountFormat.number(amount)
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
            IconView(CategoryIcon(iconKey: self.draft.category?.iconKey), size: .s24)
                .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                .background(Circle().fill(.bgPrimary))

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
                    .frame(width: Layout.removeButtonSize, height: Layout.removeButtonSize)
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

    static let iconBubbleSize: CGFloat = 40
    static let removeButtonSize: CGFloat = 24
}
