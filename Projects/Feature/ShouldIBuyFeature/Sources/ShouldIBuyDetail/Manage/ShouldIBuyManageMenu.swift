import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyManageMenu

/// 내 글의 더보기 메뉴. 수정하기, 투표 마감하기, 삭제하기와 닫기 버튼을 보인다.
/// 수정하기는 모양만 있고 눌러도 아무 일도 없다.
struct ShouldIBuyManageMenu: View {

    /// 투표 마감하기를 눌렀을 때 할 일.
    let onCloseVote: () -> Void

    /// 삭제하기를 눌렀을 때 할 일.
    let onDelete: () -> Void

    /// 닫기를 눌렀을 때 할 일.
    let onDismiss: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: .s24) {
            VStack(spacing: 0) {
                // TODO: 수정하기 기능이 정해지면 동작을 붙인다. 지금은 눌러도 아무 일도 없다.
                MenuRow(title: "수정하기", symbol: .icon(.edit)) {}
                MenuRow(title: "투표 마감하기", symbol: .clock, action: self.onCloseVote)
                MenuRow(title: "삭제하기", symbol: .icon(.trash), action: self.onDelete)
            }
            Button("닫기", action: self.onDismiss)
                .buttonStyle(.ds(.outlined))
                .padding(.horizontal, .s16)
        }
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }
}

// MARK: - MenuRow

/// 더보기 메뉴의 줄 하나. 회색 원 안의 아이콘과 글.
private struct MenuRow: View {

    /// 줄의 글.
    let title: String

    /// 원 안의 아이콘.
    let symbol: MenuSymbol

    /// 눌렀을 때 할 일.
    let action: () -> Void

    /// 뷰 본문.
    var body: some View {
        Button(action: self.action) {
            HStack(spacing: .s12) {
                self.symbolView
                    .frame(width: Constants.iconCircleSize, height: Constants.iconCircleSize)
                    .background(Color.bgSecondary, in: .circle)
                Text(self.title)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s8)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    /// 원 안의 아이콘.
    @ViewBuilder
    private var symbolView: some View {
        switch self.symbol {
        case let .icon(icon):
            IconView(icon, size: .s24)
                .foregroundStyle(.textIconPrimaryBk)
        case .clock:
            // DS에 시계 아이콘이 없어 SF Symbol을 쓴다.
            Image(systemName: "clock.fill")
                .font(.system(size: Constants.clockSymbolSize))
                .foregroundStyle(.textIconPrimaryBk)
        }
    }
}

// MARK: - MenuSymbol

/// 메뉴 줄의 아이콘.
private enum MenuSymbol {

    /// DS 아이콘.
    case icon(Icon)

    /// 시계. DS에 없다.
    case clock
}

// MARK: - Constants

/// 더보기 메뉴의 Figma 값.
private enum Constants {

    static let iconCircleSize: CGFloat = 40
    static let clockSymbolSize: CGFloat = 20
}

#Preview {
    ShouldIBuyManageMenu(onCloseVote: {}, onDelete: {}, onDismiss: {})
}
