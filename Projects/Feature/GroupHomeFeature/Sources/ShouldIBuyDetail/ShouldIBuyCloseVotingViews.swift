import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyMoreSheet

/// 살까말까 더보기 시트. 수정 / 투표 마감 / 삭제 / 닫기. (Figma 11더보기)
struct ShouldIBuyMoreSheet: View {

    /// 시트 높이.
    static let height = 316.0

    let editDidTap: () -> Void

    let closeVotingDidTap: () -> Void

    let deleteDidTap: () -> Void

    let closeDidTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: .s8) {
                self.row(
                    icon: .edit,
                    title: "수정하기",
                    subtitle: "투표가 시작돼서 제목과 이유만 바꿀 수 있어요",
                    action: self.editDidTap
                )
                self.row(
                    icon: .flag,
                    title: "투표 마감하기",
                    subtitle: "결정을 남기고 더 이상 투표를 받지 않아요",
                    action: self.closeVotingDidTap
                )
                self.row(
                    icon: .trash,
                    title: "삭제하기",
                    subtitle: "올린 방 2곳에서 모두 사라져요",
                    action: self.deleteDidTap
                )
            }
            Spacer(minLength: Space.s16.rawValue)
            Button("닫기", action: self.closeDidTap)
                .buttonStyle(.ds(.secondary))
                .padding(.horizontal, .s16)
                .padding(.bottom, .s8)
        }
        .padding(.top, .s32)
        .background(.bgWt)
    }

    private func row(
        icon: Icon,
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: .s12) {
                IconView(icon, size: .s20)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(width: Constants.iconCircleSize, height: Constants.iconCircleSize)
                    .background(.bgSecondary, in: .circle)
                VStack(alignment: .leading, spacing: .s2) {
                    Text(title)
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                    Text(subtitle)
                        .typography(.caption1)
                        .foregroundStyle(.textIconSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s8)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ShouldIBuyMoreSheet.Constants

private extension ShouldIBuyMoreSheet {

    enum Constants {

        static let iconCircleSize = 40.0
    }
}

// MARK: - ShouldIBuyCloseVotingPopup

/// 투표 마감 확인 팝업. 화면 전체를 어둡게 덮는다. (Figma 13마감팝업)
struct ShouldIBuyCloseVotingPopup: View {

    let cancelDidTap: () -> Void

    let confirmDidTap: () -> Void

    /// 나타나는 애니메이션이 끝났는지.
    @State private var isShown = false

    var body: some View {
        ZStack {
            Color.black
                .opacity(self.isShown ? Constants.dimOpacity : 0)
                .ignoresSafeArea()
                .onTapGesture { self.hideThen(self.cancelDidTap) }
            VStack(alignment: .leading, spacing: 0) {
                Text("투표를 마감할까요?")
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text("마감하면 멤버들이 더 이상 투표할 수 없어요")
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
                    .padding(.top, .s8)
                HStack(spacing: .s8) {
                    Button("취소") { self.hideThen(self.cancelDidTap) }
                        .buttonStyle(.ds(.secondary))
                    Button("마감") { self.hideThen(self.confirmDidTap) }
                        .buttonStyle(.ds(.primary))
                }
                .padding(.top, .s20)
            }
            .padding(.s20)
            .background(.bgWt, in: .rect(cornerRadius: Radius.r24))
            .padding(.horizontal, .s32)
            .scaleEffect(self.isShown ? 1 : Constants.appearScale)
            .opacity(self.isShown ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.2)) {
                self.isShown = true
            }
        }
    }

    /// 딤과 카드를 애니메이션 없이 바로 지운 뒤 동작을 부른다. 덮개가 내려가는 모습이 보이지 않게 한다.
    private func hideThen(_ action: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            self.isShown = false
        }
        action()
    }
}

// MARK: - ShouldIBuyCloseVotingPopup.Constants

private extension ShouldIBuyCloseVotingPopup {

    enum Constants {

        static let dimOpacity = 0.4

        static let appearScale = 0.94
    }
}

// MARK: - ShouldIBuyDecisionSheet

/// 마감하며 결정을 고르는 시트. 단품은 샀어요 / 안 샀어요, A/B는 A / B / 안 샀어요. (Figma 14결정선택, 15결정선택_AB)
struct ShouldIBuyDecisionSheet: View {

    /// 고를 수 있는 결정.
    enum Decision: Hashable {

        case first

        case second

        case notBought
    }

    let post: ShouldIBuyPost

    let closeDidTap: () -> Void

    let submitDidTap: () -> Void

    @State private var selection: Decision

    @State private var memo = ""

    init(post: ShouldIBuyPost, closeDidTap: @escaping () -> Void, submitDidTap: @escaping () -> Void) {
        self.post = post
        self.closeDidTap = closeDidTap
        self.submitDidTap = submitDidTap
        // 표를 더 많이 받은 쪽을 먼저 골라 둔다. 같으면 앞쪽.
        let status = post.voteStatus
        switch post.voteType {
        case .single:
            self._selection = State(initialValue: status.secondCount > status.firstCount ? .notBought : .first)
        case .choice:
            self._selection = State(initialValue: status.secondCount > status.firstCount ? .second : .first)
        }
    }

    /// 시트 높이.
    static func height(for post: ShouldIBuyPost) -> Double {
        switch post.voteType {
        case .single:
            468
        case .choice:
            554
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: .s8) {
                    Text(self.isChoice ? "어떤 걸로 결정했어요?" : "어떻게 결정했어요?")
                        .typography(.body2, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                    Text("마감하면 투표한 멤버들에게 결정이 알려져요")
                        .typography(.caption2)
                        .foregroundStyle(.textIconSecondary)
                }
                Spacer(minLength: 0)
                Button(action: self.closeDidTap) {
                    IconView(.close, size: .s24)
                        .foregroundStyle(.textIconPrimaryBk)
                        .frame(width: Constants.closeButtonSize, height: Constants.closeButtonSize)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            VStack(spacing: .s12) {
                self.options
            }
            .padding(.top, .s20)
            TextField("멤버들에게 한마디 남기기 (선택)", text: self.$memo)
                .typography(.body3)
                .padding(.horizontal, .s16)
                .frame(minHeight: Constants.memoHeight)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.r12.rawValue)
                        .strokeBorder(Color.borderDefault, lineWidth: 1)
                }
                .padding(.top, .s24)
            Spacer(minLength: 0)
            Button("마감하기", action: self.submitDidTap)
                .buttonStyle(.ds(.primary))
                .padding(.bottom, .s8)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s32)
        .background(.bgWt)
    }

    private var isChoice: Bool {
        if case .choice = self.post.voteType { return true }
        return false
    }

    @ViewBuilder
    private var options: some View {
        let status = self.post.voteStatus
        switch self.post.voteType {
        case .single:
            self.option(
                .first,
                leading: self.iconBadge(.like, color: .brand500),
                title: "샀어요",
                subtitle: "\(status.firstCount)명이 사라고 했어요"
            )
            self.option(
                .notBought,
                leading: self.iconBadge(.dislike, color: Constants.negative),
                title: "안 샀어요",
                subtitle: "\(status.secondCount)명이 사지 말라고 했어요"
            )
        case let .choice(optionA, optionB):
            self.option(
                .first,
                leading: self.thumbnail(optionA.imageURL),
                title: "A 샀어요",
                subtitle: "\(status.firstCount)명이 골랐어요"
            )
            self.option(
                .second,
                leading: self.thumbnail(optionB.imageURL),
                title: "B 샀어요",
                subtitle: "\(status.secondCount)명이 골랐어요"
            )
            self.option(
                .notBought,
                leading: self.iconBadge(.dislike, color: Constants.negative),
                title: "안 샀어요",
                subtitle: "둘 다 사지 않았어요"
            )
        }
    }

    private func option(
        _ decision: Decision,
        leading: some View,
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey
    ) -> some View {
        let isSelected = self.selection == decision
        return Button {
            self.selection = decision
        } label: {
            HStack(spacing: .s12) {
                leading
                VStack(alignment: .leading, spacing: .s2) {
                    Text(title)
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(isSelected ? Color.brand700 : Color.textIconPrimaryBk)
                    Text(subtitle)
                        .typography(.caption1)
                        .foregroundStyle(isSelected ? Color.brand700 : Color.textIconSecondary)
                }
                Spacer(minLength: 0)
                self.radio(isSelected: isSelected)
            }
            .padding(.horizontal, .s16)
            .frame(minHeight: Constants.optionHeight)
            .background(isSelected ? Color.brand50 : Color.bgWt, in: .rect(cornerRadius: Constants.optionRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.optionRadius)
                    .strokeBorder(isSelected ? Color.brand500 : Color.borderDefault, lineWidth: 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.15), value: isSelected)
    }

    private func iconBadge(_ icon: Icon, color: Color) -> some View {
        IconView(icon, size: .s20)
            .foregroundStyle(.textIconPrimaryWt)
            .frame(width: Constants.leadingSize, height: Constants.leadingSize)
            .background(color, in: .circle)
    }

    private func thumbnail(_ url: URL?) -> some View {
        Group {
            if let url {
                FittedProductImage(url: url)
            } else {
                Color.bgSecondary
            }
        }
            .frame(width: Constants.leadingSize, height: Constants.leadingSize)
            .clipShape(.rect(cornerRadius: Radius.r8))
    }

    private func radio(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? Color.brand500 : Color.borderDefault, lineWidth: Constants.radioBorder)
            if isSelected {
                Circle()
                    .fill(Color.brand500)
                    .padding(Constants.radioDotInset)
            }
        }
        .frame(width: Constants.radioSize, height: Constants.radioSize)
    }
}

// MARK: - ShouldIBuyDecisionSheet.Constants

private extension ShouldIBuyDecisionSheet {

    enum Constants {

        static let closeButtonSize = 32.0

        static let optionHeight = 76.0

        /// DS에 없는 값. 선택지 모서리.
        static let optionRadius = 16.0

        static let leadingSize = 40.0

        static let memoHeight = 56.0

        static let radioSize = 22.0

        static let radioBorder = 1.5

        static let radioDotInset = 5.0

        /// DS에 없는 값. 안 샀어요 아이콘 배경색.
        static let negative = Color(red: 236 / 255, green: 92 / 255, blue: 92 / 255)
    }
}
