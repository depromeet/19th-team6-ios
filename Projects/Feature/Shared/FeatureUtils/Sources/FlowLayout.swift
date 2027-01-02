import SwiftUI

import DesignSystem

// MARK: - FlowLayout

/// 뷰를 왼쪽부터 놓고, 줄이 차면 다음 줄로 넘기는 배치. 한 줄보다 넓은 뷰는 줄 너비로 줄인다.
///
/// ```swift
/// FlowLayout(spacing: .s8) {
///     ForEach(tags) { TagChip($0) }
/// }
/// ```
public struct FlowLayout: Layout {

    /// 뷰 사이와 줄 사이의 간격.
    private let spacing: CGFloat

    /// 배치를 만든다. `spacing`은 가로와 세로에 같이 쓴다.
    public init(spacing: Space) {
        self.spacing = spacing.rawValue
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let frames = self.frames(of: subviews, maxWidth: proposal.width ?? .infinity)

        return CGSize(
            width: frames.map(\.maxX).max() ?? 0,
            height: frames.map(\.maxY).max() ?? 0
        )
    }

    public func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        for (subview, frame) in zip(subviews, self.frames(of: subviews, maxWidth: bounds.width)) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    /// 너비가 `maxWidth`일 때 각 뷰의 자리. 왼쪽 위가 (0, 0)이다.
    private func frames(of subviews: Subviews, maxWidth: CGFloat) -> [CGRect] {
        var frames: [CGRect] = []
        var origin = CGPoint.zero
        var lineHeight: CGFloat = 0

        for subview in subviews {
            var size = subview.sizeThatFits(.unspecified)
            if size.width > maxWidth {
                size = subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
            }

            // 줄의 첫 뷰가 아니고 남은 자리에 안 들어가면 줄을 바꾼다.
            if origin.x > 0, origin.x + size.width > maxWidth {
                origin = CGPoint(x: 0, y: origin.y + lineHeight + self.spacing)
                lineHeight = 0
            }

            frames.append(CGRect(origin: origin, size: size))
            origin.x += size.width + self.spacing
            lineHeight = max(lineHeight, size.height)
        }

        return frames
    }
}

#Preview {
    FlowLayout(spacing: .s8) {
        ForEach(["학식", "아메리카노", "편의점", "버스", "넷플릭스", "통신비", "헬스장"], id: \.self) { title in
            Text(title)
                .padding(.s8)
                .background(.bgSecondary, in: .capsule)
        }
    }
    .padding(.s20)
}
