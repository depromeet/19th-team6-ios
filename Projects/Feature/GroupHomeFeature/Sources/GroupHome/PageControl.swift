import SwiftUI

import DesignSystem

// MARK: - PageControl

/// 살까말까 카드의 page control.
/// 5개 이하면 점을 모두 같은 크기로, 6개 이상이면 5칸만 보여 주고 화면 밖 카드가 있는 쪽 끝 점을 작게 그린다.
struct PageControl: View {

    /// 전체 카드 수.
    let pageCount: Int

    /// 현재 카드 순번(0부터).
    let currentIndex: Int

    /// 뷰 본문.
    var body: some View {
        HStack(spacing: Constants.spacing) {
            ForEach(0 ..< self.pageCount, id: \.self) { index in
                Circle()
                    .fill(index == self.currentIndex ? Color.textIconPrimaryBk : Color.bgDisabled)
                    .frame(width: self.dotSize(at: index), height: self.dotSize(at: index))
                    .frame(width: Constants.slotSize, height: Constants.slotSize)
            }
        }
        // 점 크기와 색.
        .animation(.easeInOut(duration: Constants.slideDuration), value: self.currentIndex)
        .offset(x: -CGFloat(self.windowStart) * (Constants.slotSize + Constants.spacing))
        // 보이는 5칸의 위치.
        .animation(.easeInOut(duration: Constants.slideDuration), value: self.windowStart)
        .frame(width: self.visibleWidth, alignment: .leading)
        .clipped()
        .accessibilityElement()
        .accessibilityLabel("전체 \(self.pageCount)페이지 중 \(self.currentIndex + 1)페이지")
    }

    /// 보이는 칸 전체의 너비.
    private var visibleWidth: CGFloat {
        let count = CGFloat(min(self.pageCount, Constants.visibleCount))
        return count * Constants.slotSize + max(count - 1, 0) * Constants.spacing
    }

    /// 지금 카드가 앞쪽(1~3번째), 가운데, 뒤쪽(마지막 3장) 중 어디인지.
    private var region: Region {
        if self.pageCount <= Constants.visibleCount {
            .all
        } else if self.currentIndex <= Constants.centerSlot {
            .front
        } else if self.currentIndex >= self.pageCount - 1 - Constants.centerSlot {
            .back
        } else {
            .middle
        }
    }

    /// 보이는 5칸 중 첫 칸에 놓인 카드 순번.
    private var windowStart: Int {
        switch self.region {
        case .all, .front:
            0
        case .middle:
            self.currentIndex - Constants.centerSlot
        case .back:
            self.pageCount - Constants.visibleCount
        }
    }

    /// 카드 순번에 해당하는 점의 지름. 보이는 칸 밖의 점은 가장 작게 두어, 밀려 들어올 때 작게 시작한다.
    private func dotSize(at index: Int) -> CGFloat {
        let slot = index - self.windowStart
        guard (0 ..< Constants.visibleCount).contains(slot) else { return Constants.smallDotSize }
        let large = Constants.largeDotSize
        let medium = Constants.mediumDotSize
        let small = Constants.smallDotSize
        let sizes = switch self.region {
        case .all:
            [large, large, large, large, large]
        case .front:
            [large, large, large, medium, small]
        case .middle:
            [small, medium, large, medium, small]
        case .back:
            [small, medium, large, large, large]
        }
        return sizes[slot]
    }
}

// MARK: - PageControl.Constants

private extension PageControl {

    /// page control에서 쓰는 수치.
    enum Constants {

        /// 한 번에 보여 주는 최대 점 수.
        static let visibleCount = 5

        /// 보이는 칸 중 가운데 칸의 순번(0부터). 가운데 구간에서는 현재 카드가 이 칸에 온다.
        static let centerSlot = 2

        /// 점 하나가 차지하는 칸의 크기. 작은 점도 이 칸의 가운데에 놓는다.
        static let slotSize: CGFloat = 8

        /// 점 사이 간격.
        static let spacing = Space.s8.rawValue

        /// 큰 점의 지름.
        static let largeDotSize: CGFloat = 8

        /// 중간 점의 지름.
        static let mediumDotSize: CGFloat = 6

        /// 작은 점의 지름. 보이는 칸 밖의 점도 이 크기다.
        static let smallDotSize: CGFloat = 4

        /// 점이 밀리고 크기가 바뀌는 시간(초). Figma에 정해진 값이 없어 투표 버튼과 맞췄다.
        static let slideDuration = 0.25
    }
}

// MARK: - PageControl.Region

private extension PageControl {

    /// 현재 카드가 놓인 구간. 구간마다 보이는 5칸과 점 크기가 다르다.
    enum Region {

        /// 카드가 5개 이하라 모두 보여 줌.
        case all

        /// 1~3번째 카드.
        case front

        /// 앞쪽 3장과 마지막 3장 사이.
        case middle

        /// 마지막 3장.
        case back
    }
}

#Preview("점 3개") {
    PageControl(pageCount: 3, currentIndex: 1)
}

#Preview("점 8개 · 가운데") {
    PageControl(pageCount: 8, currentIndex: 4)
}
