import SwiftUI

import DesignSystem

// MARK: - MenuRow

/// Figma `menu_row`. 왼쪽에 아이콘과 이름, 오른쪽에 값과 화살표를 보여 주는 메뉴 한 줄. 줄 전체가 버튼이다.
struct MenuRow: View {

    /// 메뉴 이름.
    let title: String

    /// 이름 앞의 아이콘. 없으면 `nil`이다.
    let icon: Icon?

    /// 화살표 앞에 보이는 값. 예: 앱 버전의 `1.0.0`. 없으면 `nil`이다.
    let value: String?

    /// 오른쪽 끝에 화살표를 보일지. 다른 화면으로 가지 않는 줄은 `false`다.
    let showsChevron: Bool

    /// 줄을 눌렀을 때 할 일.
    let action: () -> Void

    var body: some View {
        Button(action: self.action) {
            HStack(spacing: .s12) {
                HStack(spacing: .s8) {
                    if let icon {
                        IconView(icon, size: .s20)
                            .foregroundStyle(.textIconSecondary)
                    }

                    Text(self.title)
                        .typography(.body3, weight: .medium)
                        .foregroundStyle(.textIconPrimaryBk)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: .s4) {
                    if let value {
                        Text(value)
                            .typography(.caption1, weight: .regular)
                            .foregroundStyle(.textIconSecondary)
                    }

                    if self.showsChevron {
                        IconView(.chevronRight, size: .s20)
                            .foregroundStyle(.textIconTertiary)
                    }
                }
            }
            .padding(.vertical, .s16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPlain)
    }
}

#Preview {
    VStack(spacing: 0) {
        MenuRow(title: "내 즐겨찾기", icon: .salkkaThumbsFill, value: nil, showsChevron: true) {}
        MenuRow(title: "앱 버전", icon: .infoFill, value: "1.0.0", showsChevron: true) {}
        MenuRow(title: "로그아웃", icon: nil, value: nil, showsChevron: false) {}
    }
    .padding(.horizontal, .s16)
}
