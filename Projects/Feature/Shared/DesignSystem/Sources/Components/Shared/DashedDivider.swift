import SwiftUI

// MARK: - DashedDivider

/// 카드 안을 나누는 가로 점선. 동그란 점을 일정한 간격으로 찍는다.
public struct DashedDivider: View {

    /// 점선을 만든다.
    public init() {}

    public var body: some View {
        Line()
            .stroke(.borderDefault, style: StrokeStyle(lineWidth: Layout.lineWidth, lineCap: .round, dash: Layout.dash))
            .frame(height: Layout.lineWidth)
    }
}

// MARK: - Line

/// 가운데를 지나는 가로 한 줄.
private struct Line: Shape {

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

// MARK: - Layout

/// 점선의 Figma 값.
private enum Layout {

    static let lineWidth: CGFloat = 2
    static let dash: [CGFloat] = [0.01, 7]
}
