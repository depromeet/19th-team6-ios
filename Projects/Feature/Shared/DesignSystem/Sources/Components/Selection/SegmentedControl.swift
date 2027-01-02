import SwiftUI

// MARK: - SegmentedControl

/// Figma `segmented_control`. 선택 표시(알약)만 미끄러지고 글자색은 바로 바뀐다.
///
/// ```swift
/// SegmentedControl(selection: $tab, options: Tab.allCases, size: .large) { $0.title }
/// ```
public struct SegmentedControl<Value: Hashable & Sendable>: View {

    /// Figma `Size` variant.
    public enum Size: CaseIterable, Sendable {

        /// 글자 폭에 맞춘 작은 컨트롤.
        case small

        /// 부모 너비를 채우고 칸을 똑같이 나누는 큰 컨트롤.
        case large
    }

    /// 선택 표시의 색.
    public enum Style: Sendable {

        /// 흰 선택 표시 + 검은 글자.
        case neutral

        /// 검은 선택 표시 + 흰 글자. Figma 이름은 Brand지만 브랜드 색이 아니다. 글자가 짧아도 칸이 좁아지지 않게 최소 폭을 둔다.
        case brand
    }

    /// 선택된 값.
    @Binding private var selection: Value

    /// 고를 수 있는 값. 화면에 이 순서대로 놓인다.
    private let options: [Value]

    /// 크기.
    private let size: Size

    /// 선택 표시의 색.
    private let style: Style

    /// 값마다 보여 줄 글자.
    private let title: (Value) -> String

    /// 칸마다 컨트롤 안에서 차지하는 영역. 선택 표시를 옮길 때 쓴다.
    @State private var segmentFrames: [Value: CGRect] = [:]

    /// 선택 표시 좌표를 잴 좌표계 이름.
    private let coordinateSpaceName = "SegmentedControl"

    /// 세그먼트 컨트롤을 만든다.
    public init(
        selection: Binding<Value>,
        options: [Value],
        size: Size,
        style: Style = .neutral,
        title: @escaping (Value) -> String
    ) {
        self._selection = selection
        self.options = options
        self.size = size
        self.style = style
        self.title = title
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(self.options, id: \.self) { option in
                self.segment(option)
            }
        }
        .background(alignment: .topLeading) {
            self.thumb
        }
        .coordinateSpace(.named(self.coordinateSpaceName))
        .padding(.s4)
        .frame(maxWidth: self.size == .large ? .infinity : nil)
        .background(Capsule().fill(self.trackColor))
        // 컨트롤이 통째로 움직일 때 선택 표시와 글자가 따로 늦게 따라오지 않게 한다.
        .geometryGroup()
    }

    /// 컨트롤 배경색.
    private var trackColor: Color {
        switch self.style {
        case .neutral: self.size == .small ? .bgTertiary : .bgSecondary
        case .brand: .bgSecondary
        }
    }

    /// 선택된 칸의 글자색.
    private var selectedTextColor: Color {
        switch self.style {
        case .neutral: .textIconPrimaryBk
        case .brand: .textIconPrimaryWt
        }
    }

    /// 칸 하나.
    private func segment(_ option: Value) -> some View {
        let isSelected = option == self.selection
        return Button {
            self.selection = option
        } label: {
            Text(self.title(option))
                .typography(self.size == .small ? .caption2 : .caption1, weight: .semibold)
                .foregroundStyle(isSelected ? self.selectedTextColor : Color.textIconSecondary)
                .lineLimit(1)
                .padding(.horizontal, .s12)
                .padding(.vertical, self.size == .small ? .s4 : .s8)
                .frame(
                    minWidth: self.style == .brand ? Layout.brandSegmentMinWidth : nil,
                    maxWidth: self.size == .large ? .infinity : nil
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.dsPlain)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(self.coordinateSpaceName))
        } action: { frame in
            self.segmentFrames[option] = frame
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 선택된 칸 뒤의 알약. 선택이 바뀔 때만 slide 모션으로 움직인다.
    @ViewBuilder
    private var thumb: some View {
        if let frame = segmentFrames[selection] {
            Capsule()
                .fill(self.style == .brand ? Color.bgBk : Color.bgWt)
                .shadow(color: .black.opacity(self.style == .brand ? 0 : 0.08), radius: 2, y: 1)
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
                .dsAnimation(.slide, value: self.selection)
        }
    }
}

// MARK: - Layout

/// 세그먼트 컨트롤의 Figma 값.
private enum Layout {

    static let brandSegmentMinWidth: CGFloat = 52
}

#Preview {
    @Previewable @State var small = "주"
    @Previewable @State var large = "지출"
    VStack(spacing: .s24) {
        SegmentedControl(selection: $small, options: ["주", "월"], size: .small) { $0 }
        SegmentedControl(selection: $small, options: ["주", "월"], size: .small, style: .brand) { $0 }
        SegmentedControl(selection: $large, options: ["지출", "수입", "이체"], size: .large) { $0 }
    }
    .padding(.s20)
}
