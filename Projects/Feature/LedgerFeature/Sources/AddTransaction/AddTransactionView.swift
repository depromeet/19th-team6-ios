import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - AddTransactionView

/// 내역추가 화면. 영수증 카드 안에서 한 줄씩 입력해 쌓고, 쌓은 줄을 한 번에 기록한다.
struct AddTransactionView: View {

    /// 띄운 시트.
    enum Sheet: Identifiable {

        /// 카테고리 시트. 금액 단계에서 열면 "카테고리 변경"이다.
        case category(isChangeMode: Bool)

        /// 기록할 날짜를 고르는 시트.
        case date

        var id: String {
            switch self {
            case let .category(isChangeMode): "category-\(isChangeMode)"
            case .date: "date"
            }
        }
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

    /// 띄운 시트. 없으면 `nil`이다.
    @State private var presentedSheet: Sheet?

    /// 띄운 시트의 내용 높이. 시트 높이를 내용에 맞추는 데 쓴다.
    @State private var sheetHeight: CGFloat = 0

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

    /// 내역추가 화면을 만든다.
    init(viewModel: AddTransactionViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            self.header

            ScrollView {
                self.receipt
                    .padding(.horizontal, .s16)
                    .padding(.vertical, .s16)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) {
            self.bottomButtons
        }
        .background(Color.bgSecondary.ignoresSafeArea())
        .toolbarVisibility(.hidden, for: .navigationBar)
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .sheet(item: self.$presentedSheet, onDismiss: self.focusAfterSheet) { sheet in
            self.sheetContent(sheet)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    self.sheetHeight = height
                }
                .presentationDetents([.height(self.sheetHeight)])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(Radius.r24.rawValue)
                .presentationBackground(.bgWt)
        }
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

// MARK: - 헤더

private extension AddTransactionView {

    /// 뒤로 가기, 기록할 날짜, 날짜 수정 버튼.
    var header: some View {
        HStack(spacing: 0) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기") {
                self.close()
            }
            .disabled(self.viewModel.isRecording)

            Text(self.recordDateTitle)
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                self.presentedSheet = .date
            } label: {
                Text("날짜 수정")
                    .underline()
                    .frame(height: Layout.headerButtonHeight)
            }
            .buttonStyle(.dsText(.small))
            .disabled(self.viewModel.isRecording)
        }
        .padding(.leading, .s4)
        .padding(.trailing, .s16)
        .frame(height: Layout.headerHeight)
    }

    /// 기록할 날짜 제목. 예: 2026년 11월 20일 → "11월 20일 (금)".
    var recordDateTitle: String {
        let calendar = self.viewModel.calendar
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

    /// 입력 줄, 쌓아 둔 줄, 즐겨찾기를 구역으로 나눈 영수증 카드.
    var receipt: some View {
        ReceiptCard {
            DraftInputRow(
                draft: self.viewModel.currentDraft,
                content: Binding {
                    self.viewModel.currentDraft.content
                } set: {
                    self.viewModel.updateContent($0)
                },
                onAmountInput: { text in
                    if self.viewModel.updateAmount(text: text) {
                        self.showToast("최대 \(AmountFormat.number(LedgerPolicy.maximumAmount))원까지 입력할 수 있어요")
                    }
                    return self.viewModel.currentDraft.amount
                },
                focusedField: self.$focusedField,
                onCategoryTap: {
                    self.presentedSheet = .category(isChangeMode: self.viewModel.currentDraft.step == .amount)
                }
            )
            .padding(.horizontal, .s20)
            .padding(.top, .s16)
            .padding(.bottom, .s4)

            if !self.viewModel.addedDrafts.isEmpty {
                self.addedDrafts
            }

            self.favorites
        }
    }

    /// 쌓아 둔 줄들. 줄 사이에 점선을 긋는다.
    var addedDrafts: some View {
        VStack(spacing: .s8) {
            ForEach(self.viewModel.addedDrafts) { draft in
                if draft.id != self.viewModel.addedDrafts.first?.id {
                    DashedDivider()
                }

                AddedDraftRow(draft: draft) {
                    self.viewModel.removeAddedDraft(id: draft.id)
                }
            }
        }
        .padding(.horizontal, .s20)
        .padding(.vertical, .s8)
    }

    /// 즐겨찾기 구역.
    var favorites: some View {
        VStack(alignment: .leading, spacing: .s20) {
            Text("즐겨찾기")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconSecondary)

            // TODO: 즐겨찾기 데이터가 생기면 칩 목록 넣기

            HStack(spacing: .s2) {
                IconView(.info, size: .s16)
                Text("즐겨찾기 편집은 마이페이지에서 가능해요")
                    .typography(.caption2, weight: .medium)
            }
            .foregroundStyle(.textIconTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
        let isTyping = draft.category != nil || !draft.content.isEmpty || draft.amount > 0

        Group {
            if isTyping {
                self.stepButton(draft)
            } else if !self.viewModel.addedDrafts.isEmpty {
                self.recordButtons
            }
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s8)
    }

    /// 내용 단계면 "금액 입력하기", 금액 단계면 "추가하기".
    func stepButton(_ draft: TransactionDraft) -> some View {
        switch draft.step {
        case .content:
            Button("금액 입력하기") {
                self.viewModel.proceedToAmount()
                self.focusedField = .amount
            }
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

    /// "공유하지 않고 기록하기"와 "N개 공유하기".
    var recordButtons: some View {
        VStack(spacing: .s16) {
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
        let showToast = self.showToast
        let dismiss = self.dismiss

        do {
            guard try await self.viewModel.record() else {
                return
            }

            showToast("작성을 완료했어요")
            dismiss()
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
        case let .category(isChangeMode):
            CategorySheet(
                categories: self.viewModel.categories,
                selectedCategory: self.viewModel.currentDraft.category,
                isChangeMode: isChangeMode
            ) { category in
                self.viewModel.selectCategory(category)
            }
        case .date:
            RecordDateSheet(
                selectedDate: self.viewModel.recordDate,
                calendar: self.viewModel.calendar,
                isSelectable: self.viewModel.isSelectable
            ) { date in
                self.viewModel.selectDate(date)
            }
        }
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

    /// 내용 칸의 글자.
    @Binding var content: String

    /// 금액 칸에 입력한 글자를 넘기고, 받아들인 뒤의 금액을 돌려받는다.
    let onAmountInput: (String) -> Int

    /// 키보드를 받은 칸.
    var focusedField: FocusState<AddTransactionView.Field?>.Binding

    /// 카테고리 버튼을 눌렀을 때 할 일.
    let onCategoryTap: () -> Void

    /// 금액 칸에 보이는 글자. 입력할 때마다 받아들인 금액을 쉼표 넣은 숫자로 다시 쓴다.
    @State private var amountText = ""

    var body: some View {
        HStack(spacing: .s8) {
            Button(action: self.onCategoryTap) {
                self.categoryIcon
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .background(Circle().fill(.bgPrimary))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(self.draft.category?.name ?? "카테고리 선택")

            ZStack {
                TextField("내용을 입력해주세요", text: self.$content)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .focused(self.focusedField, equals: .content)
                    .submitLabel(.next)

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
    }

    /// 고른 카테고리 아이콘. 고르기 전엔 회색 더보기 아이콘이다.
    @ViewBuilder
    private var categoryIcon: some View {
        if let category = self.draft.category {
            IconView(CategoryIcon(iconKey: category.iconKey), size: .s24)
        } else {
            IconView(.more, size: .s24)
                .foregroundStyle(.textIconTertiary)
        }
    }

    /// 금액 칸. 내용 단계에선 회색 "0원"만 보인다.
    @ViewBuilder
    private var amountField: some View {
        switch self.draft.step {
        case .content:
            Text("0원")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconTertiary)
        case .amount:
            HStack(spacing: .s4) {
                HStack(spacing: 0) {
                    Text(self.isIncome ? "+" : "-")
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
                .typography(.body3, weight: .semibold)
                .foregroundStyle(self.isIncome ? .brand600 : .textIconPrimaryBk)
                .fixedSize()

                Text("원")
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
        }
    }

    /// 수입 카테고리를 골랐는지.
    private var isIncome: Bool {
        self.draft.category?.type == .income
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

            Text(self.amountText)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(self.draft.category?.type == .income ? .brand600 : .textIconPrimaryBk)

            Button(action: self.onRemove) {
                IconView(.close, size: .s16)
                    .foregroundStyle(.textIconTertiary)
                    .frame(width: Layout.removeButtonSize, height: Layout.removeButtonSize)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(self.draft.trimmedContent) 삭제")
        }
    }

    /// 지출은 `-4,500원`, 수입은 `+2,500,000원`.
    private var amountText: String {
        let number = AmountFormat.number(self.draft.amount)
        return self.draft.category?.type == .income ? "+\(number)원" : "-\(number)원"
    }
}

// MARK: - Layout

/// 내역추가 화면의 Figma 값.
private enum Layout {

    static let headerHeight: CGFloat = 54
    static let headerButtonHeight: CGFloat = 32
    static let iconBubbleSize: CGFloat = 40
    static let removeButtonSize: CGFloat = 24
}
