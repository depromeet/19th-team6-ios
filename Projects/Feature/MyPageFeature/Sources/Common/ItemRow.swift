import SwiftUI

import DesignSystem

// MARK: - ItemRow

/// 내 카테고리와 내 즐겨찾기 목록의 한 줄. 연한 색 동그라미 안의 카테고리 아이콘 옆에 이름을 둔다.
struct ItemRow: View {

    /// 카테고리 아이콘.
    let icon: CategoryIcon

    /// 아이콘 옆 글자.
    let title: String

    /// 화살표 앞에 보일 금액. 색은 쓰는 쪽이 정한다. 보일 금액이 없으면 `nil`이다.
    var amount: Text?

    /// 오른쪽 화살표를 보일지. 누를 수 있는 줄만 보인다.
    var showsChevron = false

    var body: some View {
        ItemRowLayout(title: self.title, bubbleColor: self.icon.backgroundColor) {
            IconView(self.icon, size: .s24)
        } trailing: {
            HStack(spacing: .s4) {
                self.amount
                    .typography(.body3, weight: .semibold)

                if self.showsChevron {
                    IconView(.chevronRight, size: .s16)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .fixedSize()
        }
    }
}

// MARK: - AddItemRow

/// 목록 맨 위의 "항목 추가하기" 줄.
struct AddItemRow: View {

    /// 눌렀을 때 할 일.
    let action: () -> Void

    var body: some View {
        Button(action: self.action) {
            ItemRowLayout(title: "항목 추가하기", bubbleColor: .bgSecondary) {
                // 시안은 점 세 개가 세로로 놓인다.
                IconView(.more, size: .s24)
                    .foregroundStyle(.textIconPrimaryBk)
                    .rotationEffect(.degrees(90))
            } trailing: {
                EmptyView()
            }
        }
        .buttonStyle(.dsPlain)
    }
}

// MARK: - ItemRowLayout

/// 동그라미, 이름, 오른쪽 내용을 놓는 틀.
private struct ItemRowLayout<Icon: View, Trailing: View>: View {

    /// 아이콘 옆 글자.
    let title: String

    /// 아이콘 뒤 동그라미 색.
    let bubbleColor: Color

    /// 동그라미 안에 넣을 아이콘.
    @ViewBuilder let icon: Icon

    /// 오른쪽 끝에 놓을 내용.
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: .s12) {
            self.icon
                .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                .background(self.bubbleColor, in: .circle)

            Text(self.title)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            self.trailing
        }
        .padding(.vertical, .s8)
        .contentShape(Rectangle())
    }
}

// MARK: - Layout

/// 목록 줄의 Figma 값.
private enum Layout {

    static let iconBubbleSize: CGFloat = 40
}
