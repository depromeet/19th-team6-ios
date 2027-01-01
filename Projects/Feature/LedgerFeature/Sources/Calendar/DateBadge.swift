import SwiftUI

import DesignSystem

// MARK: - DateBadge

/// Figma `date_state`. 날짜 숫자와 그 뒤의 모양. 모양과 색은 그날의 상태가 정한다.
struct DateBadge: View {

    /// 날짜의 상태. 이름이 모양 에셋 이름에 들어간다. 예: `success` → `date_success`, `date_success_line`.
    enum State: String {

        /// 고를 수 없는 미래. 골라도 모양이 바뀌지 않는다.
        case disabled

        /// 오늘.
        case today

        /// 목표를 지킨 지난 날.
        case success

        /// 목표를 넘긴 지난 날.
        case failed

        /// 목표가 없어 달성 여부를 모르는 지난 날.
        case empty
    }

    /// 날짜 숫자. 예: 12월 27일이면 27.
    let number: Int

    /// 날짜의 상태.
    let state: State

    /// 고른 날짜인지. 고르면 모양 안쪽에 테두리를 두른다.
    let isSelected: Bool

    var body: some View {
        Text("\(self.number)")
            .typography(.caption2, weight: .medium)
            .foregroundStyle(self.numberColor)
            .frame(width: Layout.size, height: Layout.size)
            .background {
                if let fillColor = self.fillColor {
                    Image(decorative: "date_\(self.state.rawValue)", bundle: .module)
                        .foregroundStyle(fillColor)
                }

                if let lineColor = self.lineColor {
                    Image(decorative: "date_\(self.state.rawValue)_line", bundle: .module)
                        .foregroundStyle(lineColor)
                }
            }
    }

    /// 모양을 채우는 색. 점선만 있는 상태면 `nil`이다.
    private var fillColor: Color? {
        switch self.state {
        case .today: .bgSecondary
        case .success: .brand200
        case .failed: .bgDangerSubtle
        case .disabled, .empty: nil
        }
    }

    /// 테두리 색. 채운 모양은 고른 날짜에만 테두리가 있고, 아니면 `nil`이다.
    private var lineColor: Color? {
        switch self.state {
        case .disabled: .borderDefault
        case .today: self.isSelected ? .borderStrong : nil
        case .success: self.isSelected ? .brand500 : nil
        case .failed: self.isSelected ? .bgDanger : nil
        case .empty: self.isSelected ? .borderStrong : .borderDefault
        }
    }

    /// 날짜 숫자 색.
    private var numberColor: Color {
        switch self.state {
        case .disabled: .textIconTertiary
        case .today, .success: .textIconPrimaryBk
        case .failed: .textIconDanger
        case .empty: self.isSelected ? .textIconPrimaryBk : .textIconSecondary
        }
    }
}

// MARK: - Layout

/// 날짜 표시의 Figma 값.
private enum Layout {

    static let size: CGFloat = 32
}

#Preview {
    HStack(spacing: .s8) {
        ForEach([DateBadge.State.disabled, .today, .success, .failed, .empty], id: \.self) { state in
            VStack(spacing: .s8) {
                DateBadge(number: 20, state: state, isSelected: false)
                DateBadge(number: 20, state: state, isSelected: true)
            }
        }
    }
    .padding(.s20)
}
