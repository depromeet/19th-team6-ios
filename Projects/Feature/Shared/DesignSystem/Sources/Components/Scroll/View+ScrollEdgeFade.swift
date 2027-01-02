import SwiftUI

// MARK: - scrollEdgeFade

public extension View {

    /// 세로 스크롤에 붙인다. 내용이 더 있는 쪽 끝만 흐리게 해서 더 넘길 수 있다는 걸 알린다.
    ///
    /// ```swift
    /// ScrollView { self.grid }
    ///     .scrollEdgeFade()
    /// ```
    func scrollEdgeFade() -> some View {
        self.modifier(ScrollEdgeFadeModifier())
    }
}

// MARK: - ScrollEdgeFadeModifier

/// 스크롤 위치를 보고 위아래 끝을 흐리게 가린다.
private struct ScrollEdgeFadeModifier: ViewModifier {

    /// 가려진 내용이 있는 쪽. 다 보이면 비어 있다.
    @State private var hiddenEdges: VerticalEdge.Set = []

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: VerticalEdge.Set.self) { geometry in
                // 소수점 오차로 끝에서도 남은 것처럼 보이지 않게 1pt를 봐준다.
                var edges: VerticalEdge.Set = []
                if geometry.visibleRect.minY > 1 {
                    edges.insert(.top)
                }
                if geometry.visibleRect.maxY < geometry.contentSize.height - 1 {
                    edges.insert(.bottom)
                }
                return edges
            } action: { _, edges in
                self.hiddenEdges = edges
            }
            .mask {
                VStack(spacing: 0) {
                    self.edge(.top, from: .top, to: .bottom)
                    Color.black
                    self.edge(.bottom, from: .bottom, to: .top)
                }
            }
    }

    /// 한쪽 끝을 가리는 그라데이션. 가려진 내용이 없으면 그대로 보인다.
    private func edge(_ edge: VerticalEdge.Set, from start: UnitPoint, to end: UnitPoint) -> some View {
        LinearGradient(
            colors: [.black.opacity(self.hiddenEdges.contains(edge) ? 0 : 1), .black],
            startPoint: start,
            endPoint: end
        )
        .frame(height: Layout.fadeHeight)
    }
}

// MARK: - Layout

/// 스크롤 끝 흐림의 Figma 값.
private enum Layout {

    static let fadeHeight: CGFloat = 40
}

#Preview {
    ScrollView {
        VStack(spacing: .s12) {
            ForEach(1 ... 20, id: \.self) { Text("\($0)번째 줄") }
        }
        .frame(maxWidth: .infinity)
    }
    .scrollEdgeFade()
    .frame(height: 240)
}
