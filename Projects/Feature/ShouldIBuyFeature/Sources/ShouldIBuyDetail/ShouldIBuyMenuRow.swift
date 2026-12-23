import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyMenuRow

/// 더보기 메뉴 시트의 줄 하나. 회색 원 안의 아이콘과 글.
struct ShouldIBuyMenuRow: View {

    /// 줄의 글.
    let title: String

    /// 원 안의 아이콘.
    let symbol: ShouldIBuyMenuSymbol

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

// MARK: - ShouldIBuyMenuSymbol

/// 메뉴 줄의 아이콘.
enum ShouldIBuyMenuSymbol {

    /// DS 아이콘.
    case icon(Icon)

    /// 시계. DS에 없다.
    case clock
}

// MARK: - Constants

/// 메뉴 줄의 Figma 값.
private enum Constants {

    static let iconCircleSize: CGFloat = 40
    static let clockSymbolSize: CGFloat = 20
}

#Preview {
    ShouldIBuyMenuRow(title: "삭제하기", symbol: .icon(.trash)) {}
}
