import SwiftUI

// MARK: - PageControl

/// Figma `page_control`. 지금 카드의 점만 길쭉하고, 최대 5칸을 보여 준다.
/// 6개 이상이면 보이지 않는 카드가 남은 쪽 끝 점을 작게 그린다.
/// `CardCarousel`은 이 점을 스스로 그린다. 캐러셀 없이 점만 필요할 때 직접 쓴다.
///
/// ```swift
/// PageControl(pageCount: 3, currentIndex: 0)
/// ```
public struct PageControl: View {

    /// 전체 카드 수.
    let pageCount: Int

    /// 지금 카드의 인덱스.
    let currentIndex: Int

    /// 보이는 5칸 중 첫 칸에 놓인 카드의 인덱스.
    @State private var windowStart: Int

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 카드 수와 지금 카드로 점을 만든다.
    public init(pageCount: Int, currentIndex: Int) {
        self.pageCount = pageCount
        self.currentIndex = currentIndex
        self._windowStart = State(initialValue: Self.windowStart(pageCount: pageCount, currentIndex: currentIndex))
    }

    public var body: some View {
        HStack(spacing: .s6) {
            ForEach(0 ..< self.pageCount, id: \.self) { index in
                self.dot(at: index)
            }
        }
        .dsAnimation(.slide, value: self.currentIndex)
        .offset(x: -CGFloat(self.windowStart) * (Constant.dotSize + Space.s6.rawValue))
        .frame(width: self.visibleWidth, alignment: .leading)
        .clipped()
        .onChange(of: Self.windowStart(pageCount: self.pageCount, currentIndex: self.currentIndex)) { old, new in
            // 끝과 처음 사이를 건너면 칸이 한 번에 바뀌므로 밀지 않고 점 크기만 바꾼다.
            let slide = abs(new - old) == 1 ? Motion.slide.animation(reduceMotion: self.reduceMotion) : nil
            var transaction = Transaction(animation: slide)
            transaction.disablesAnimations = slide == nil
            withTransaction(transaction) {
                self.windowStart = new
            }
        }
        .accessibilityElement()
        .accessibilityLabel("카드")
        .accessibilityValue("전체 \(self.pageCount)개 중 \(self.currentIndex + 1)번째")
    }

    /// 점 하나. 작은 점도 큰 점과 같은 칸의 가운데에 놓는다.
    private func dot(at index: Int) -> some View {
        let isCurrent = index == self.currentIndex
        let size = self.dotSize(at: index)

        return Capsule()
            .fill(isCurrent ? Color.brand700 : Color.textIconTertiary)
            .frame(width: isCurrent ? Constant.currentDotWidth : size, height: size)
            .frame(width: isCurrent ? Constant.currentDotWidth : Constant.dotSize, height: Constant.dotSize)
    }

    /// 보이는 칸 전체의 너비.
    private var visibleWidth: CGFloat {
        let otherCount = CGFloat(min(self.pageCount, Constant.visibleCount) - 1)
        return Constant.currentDotWidth + otherCount * (Constant.dotSize + Space.s6.rawValue)
    }

    /// 점의 높이. 보이지 않는 카드가 남은 쪽은 끝 칸이 가장 작고 그 안쪽 칸이 중간이다.
    private func dotSize(at index: Int) -> CGFloat {
        let slotsToStart = self.windowStart > 0 ? index - self.windowStart : Constant.visibleCount
        let windowEnd = self.windowStart + Constant.visibleCount
        let slotsToEnd = windowEnd < self.pageCount ? windowEnd - 1 - index : Constant.visibleCount

        return switch min(slotsToStart, slotsToEnd) {
        case ...0: Constant.smallDotSize
        case 1: Constant.mediumDotSize
        default: Constant.dotSize
        }
    }

    /// 지금 카드가 가운데 칸에 오는 첫 칸. 양 끝에서는 더 밀리지 않는다.
    private static func windowStart(pageCount: Int, currentIndex: Int) -> Int {
        let lastStart = max(pageCount - Constant.visibleCount, 0)
        return min(max(currentIndex - Constant.visibleCount / 2, 0), lastStart)
    }
}

// MARK: - Constant

/// 페이지 점의 Figma 값.
private enum Constant {

    static let visibleCount = 5

    static let currentDotWidth: CGFloat = 16
    static let dotSize: CGFloat = 8
    static let mediumDotSize: CGFloat = 6
    static let smallDotSize: CGFloat = 4
}

#Preview {
    VStack(spacing: .s24) {
        PageControl(pageCount: 3, currentIndex: 1)
        PageControl(pageCount: 8, currentIndex: 0)
        PageControl(pageCount: 8, currentIndex: 4)
    }
}
