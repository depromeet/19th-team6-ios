import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCloseVoteSheet

/// 어떻게 결정했는지 고르며 투표를 마감하는 시트. 처음엔 아무것도 고르지 않은 채로 뜨고, 결정을 골라야 마감하기를 누를 수 있다.
struct ShouldIBuyCloseVoteSheet: View {

    /// 고르고 있는 결정과 한마디. 시트를 열 때마다 비어 있는 상태로 만든다.
    @State private var draft: ShouldIBuyCloseVoteDraft

    /// 한마디 칸에 보이는 글자. 입력할 때마다 받아들인 한마디로 다시 쓴다.
    @State private var messageText = ""

    /// 마감하기를 눌렀을 때 고른 결정을 넘길 곳.
    let onConfirm: (Vote.Decision) -> Void

    /// 닫기(×)를 눌렀을 때 할 일.
    let onDismiss: () -> Void

    /// 투표 종류로 선택지를 만들어 시트를 만든다.
    init(kind: Vote.Kind, onConfirm: @escaping (Vote.Decision) -> Void, onDismiss: @escaping () -> Void) {
        self._draft = State(initialValue: ShouldIBuyCloseVoteDraft(kind: kind))
        self.onConfirm = onConfirm
        self.onDismiss = onDismiss
    }

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: .s24) {
            DSSheetHeader(
                title: "투표를 마감할까요?",
                message: "마감 시 투표가 종료되며, 멤버들에게 결과가 공유돼요",
                onClose: self.onDismiss
            )
            VStack(spacing: .s8) {
                ForEach(self.draft.options) { option in
                    OptionRow(option: option, isSelected: option.outcome == self.draft.outcome) {
                        self.draft.select(option.outcome)
                    }
                }
            }
            TextField("멤버들에게 한마디 남기기 (선택)", text: self.$messageText, axis: .vertical)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .padding(.s16)
                .background {
                    RoundedRectangle(cornerRadius: .r8)
                        .strokeBorder(Color.borderDefault, lineWidth: Layout.borderWidth)
                }
                .onChange(of: self.messageText) { _, text in
                    self.draft.updateMessage(text)
                    self.messageText = self.draft.message
                }
            Button("마감하기") {
                guard let decision = self.draft.decision else { return }

                self.onConfirm(decision)
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.draft.outcome == nil)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }
}

// MARK: - OptionRow

/// 결정 하나의 줄. 고르면 초록 테두리와 배경, 오른쪽 라디오가 켜진다.
private struct OptionRow: View {

    /// 보여 줄 결정.
    let option: ShouldIBuyCloseVoteDraft.Option

    /// 골랐는지.
    let isSelected: Bool

    /// 눌렀을 때 할 일.
    let action: () -> Void

    /// 뷰 본문.
    var body: some View {
        Button(action: self.action) {
            HStack(spacing: .s12) {
                self.symbol
                    .frame(width: Layout.symbolSize, height: Layout.symbolSize)
                Text(self.option.title)
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(self.isSelected ? Color.brand700 : Color.textIconPrimaryBk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                self.radio
            }
            .padding(.s16)
            .background(self.isSelected ? Color.brand100 : Color.bgWt, in: .rect(cornerRadius: .r8))
            .overlay {
                RoundedRectangle(cornerRadius: .r8)
                    .strokeBorder(
                        self.isSelected ? Color.brand500 : Color.borderDefault,
                        lineWidth: self.isSelected ? Layout.selectedBorderWidth : Layout.borderWidth
                    )
            }
            .contentShape(.rect(cornerRadius: .r8))
        }
        .buttonStyle(.dsPlain)
    }

    /// 결정 앞의 그림. 엄지 아이콘은 색 원 안에, 상품 사진은 둥근 사각형 안에 그린다.
    @ViewBuilder
    private var symbol: some View {
        switch self.option.symbol {
        case .like:
            IconView(.like, size: .s24)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.brand500, in: .circle)
        case .dislike:
            IconView(.dislike, size: .s24)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.bgDanger, in: .circle)
        case let .product(url):
            RemoteImageView(url: url)
                .clipShape(.rect(cornerRadius: .r8))
                .overlay {
                    RoundedRectangle(cornerRadius: .r8)
                        .strokeBorder(Color.borderSubtle, lineWidth: Layout.borderWidth)
                }
        }
    }

    /// 오른쪽 라디오. 고르면 초록 원 가운데에 흰 점이 생기고, 고르지 않으면 회색 테두리만 있다.
    private var radio: some View {
        ZStack {
            if self.isSelected {
                Circle().fill(Color.brand500)
                Circle()
                    .fill(Color.bgWt)
                    .frame(width: Layout.radioDotSize, height: Layout.radioDotSize)
            } else {
                Circle().fill(Color.bgWt)
                Circle().strokeBorder(Color.borderDefault, lineWidth: Layout.radioLineWidth)
            }
        }
        .frame(width: Layout.radioSize, height: Layout.radioSize)
        .padding(Layout.radioInset)
    }
}

// MARK: - Layout

/// 마감 시트의 Figma 값.
private enum Layout {

    static let symbolSize: CGFloat = 40
    static let borderWidth: CGFloat = 1
    static let selectedBorderWidth: CGFloat = 1.5

    static let radioSize: CGFloat = 22
    static let radioInset: CGFloat = 1
    static let radioLineWidth: CGFloat = 1.5
    static let radioDotSize: CGFloat = 9
}

#Preview {
    ShouldIBuyCloseVoteSheet(
        kind: .single(.init(id: 0, price: 10000, imageURLs: [], link: nil)),
        onConfirm: { _ in },
        onDismiss: {}
    )
}
