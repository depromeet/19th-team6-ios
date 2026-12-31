import SwiftUI

public extension View {

    /// 불러오는 동안 보일 자리 표시로 바꾼다. 글자와 이미지를 회색으로 가리고 그 위로 빛이 지나가며, 눌리지 않는다.
    /// 자리 크기만 맞으면 되므로 아무 값이나 넣은 실제 뷰에 붙인다.
    ///
    /// ```swift
    /// CommentRow(comment: .placeholder)
    ///     .skeleton()
    /// ```
    func skeleton() -> some View {
        redacted(reason: .placeholder)
            .modifier(ShimmerModifier())
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("로딩 중")
    }
}

// MARK: - ShimmerModifier

/// 그려진 부분 위로만 왼쪽에서 오른쪽으로 빛을 반복해 흘리는 모디파이어. 동작 줄이기가 켜져 있으면 흘리지 않는다.
private struct ShimmerModifier: ViewModifier {

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 내용 위에 지나가는 빛을 얹는다.
    func body(content: Content) -> some View {
        content
            .overlay {
                if !self.reduceMotion {
                    self.light
                        .blendMode(.sourceAtop)
                }
            }
            .compositingGroup()
    }

    /// 지나가는 빛. 시각으로 위치를 정해, 따로 붙인 자리 표시끼리도 함께 움직인다.
    private var light: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { proxy in
                let lightWidth = proxy.size.width * Constant.Layout.lightWidthRatio
                let progress = self.progress(at: timeline.date)

                LinearGradient(
                    colors: [.clear, .white.opacity(Constant.Layout.lightOpacity), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: lightWidth)
                .offset(x: -lightWidth + (proxy.size.width + lightWidth) * progress)
            }
        }
    }

    /// 한 번 지나가는 동안의 진행 정도. 예: 시작 → `0`, 절반 → `0.5`
    private func progress(at date: Date) -> Double {
        let duration = Motion.shimmerDuration
        return date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: duration) / duration
    }
}

// MARK: - Constant

/// 지나가는 빛의 모양.
private enum Constant {

    enum Layout {

        static let lightWidthRatio: CGFloat = 0.7
        static let lightOpacity: Double = 0.7
    }
}

#Preview {
    HStack(spacing: .s12) {
        Avatar(url: nil, size: .s40)
        VStack(alignment: .leading, spacing: .s4) {
            Text("닉네임")
                .typography(.body3, weight: .semibold)
            Text("불러오는 동안 보이는 자리")
                .typography(.caption1)
        }
    }
    .skeleton()
    .padding(.s20)
}
