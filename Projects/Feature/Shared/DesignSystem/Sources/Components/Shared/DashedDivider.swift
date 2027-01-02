import SwiftUI

// MARK: - DashedDivider

/// 카드의 점선이나 문서의 파선으로 내용을 구분한다.
///
/// ```swift
/// DashedDivider(style: .dashed)
/// ```
public struct DashedDivider: View {

    /// 선의 두께와 반복 간격을 결정한다.
    public enum Style {

        case dotted
        case dashed
    }

    /// 같은 스타일에서 그리는 선과 차지하는 높이를 일치시킨다.
    private let stroke: StrokeStyle

    /// 기존 카드에는 기본 점선을 유지한다.
    public init(style: Style = .dotted) {
        self.stroke = style == .dotted ? Layout.dotted : Layout.dashed
    }

    public var body: some View {
        Line()
            .stroke(.borderDefault, style: self.stroke)
            .frame(height: self.stroke.lineWidth)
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

    static let dotted = StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.01, 7])
    static let dashed = StrokeStyle(lineWidth: 1, lineCap: .round, dash: [6, 4])
}
