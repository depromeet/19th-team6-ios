import SwiftUI

// MARK: - ReceiptCard

/// Figma `receipt`. 영수증 모양 카드.
///
/// 넣은 뷰들을 위에서부터 쌓고, **뷰와 뷰 사이마다 양옆이 파인 절취선**을 넣는다. 바닥에는 톱니를 붙인다.
/// 절취선과 톱니는 카드가 그리므로 쓰는 쪽은 구역 내용만 넣는다. 안쪽 여백은 각 구역이 정한다.
///
/// ```swift
/// ReceiptCard {
///     Text("일일 지출 내역")        // 구역 1
///
///     VStack {                     // 구역 2: 뷰가 여럿이면 VStack으로 묶어 하나의 구역으로 처리
///         Text("학식")
///         Text("버스")
///     }
///
///     if hasIncome {               // 구역 3: 조건이 거짓이면 앞 절취선도 같이 빠진다
///         VStack {
///             Text("수입")
///             Text("월급")
///         }
///     }
/// }
/// ```
///
/// 결과:
///
/// ```
/// ╭──────────────────╮
/// │ 일일 지출 내역     │  구역 1
/// ◗ - - - - - - - - ◖  절취선 (카드가 넣음)
/// │ 학식              │  구역 2
/// │ 버스              │
/// ◗ - - - - - - - - ◖  절취선 (hasIncome이 거짓이면 없음)
/// │ 수입              │  구역 3
/// │ 월급              │
/// ╰◡◡◡◡◡◡◡◡◡◡◡◡◡◡◡◡◡◡╯  톱니 (카드가 넣음)
/// ```
///
/// `Group`이나 `ForEach`를 바로 넣으면 그 안의 뷰가 하나씩 따로 구역이 되어 줄마다 절취선이 생긴다.
public struct ReceiptCard<Content: View>: View {

    /// 카드에 쌓을 구역들.
    private let content: Content

    /// 구역들을 받아 카드를 만든다.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            Group(subviews: self.content) { sections in
                ForEach(sections) { section in
                    if section.id != sections.first?.id {
                        DashedDivider()
                            .padding(.horizontal, .s16)
                            .frame(height: Layout.perforationHeight)
                            .anchorPreference(key: PerforationCentersKey.self, value: .center) { [$0] }
                    }

                    section
                }
            }

            // 톱니가 파일 자리. 내용이 톱니에 가리지 않도록 빈 띠를 둔다.
            Color.clear
                .frame(height: Layout.scallopStripHeight)
        }
        // 위에서 모은 절취선 위치들을 받아 카드 모양을 그린다.
        // 위치는 절취선 기준이라, 배경 좌표(proxy)로 바꿔 y만 꺼낸다.
        .backgroundPreferenceValue(PerforationCentersKey.self) { anchors in
            GeometryReader { proxy in
                ReceiptShape(perforationCenterYs: anchors.map { proxy[$0].y })
                    .fill(.bgWt)
                    .shadow(
                        color: .black.opacity(Layout.shadowOpacity),
                        radius: Layout.shadowRadius,
                        y: Layout.shadowY
                    )
            }
        }
    }
}

// MARK: - PerforationCentersKey

/// 카드 안 절취선들의 가운데 위치를 모은다. 절취선마다 하나씩 보내고, 카드 배경이 다 모인 목록을 받는다.
private struct PerforationCentersKey: PreferenceKey {

    static var defaultValue: [Anchor<CGPoint>] { [] }

    static func reduce(value: inout [Anchor<CGPoint>], nextValue: () -> [Anchor<CGPoint>]) {
        value.append(contentsOf: nextValue())
    }
}

// MARK: - ReceiptShape

/// 영수증 카드의 외곽선. 위 모서리는 둥글고, 절취선 높이의 양옆에 반원 홈, 바닥에 반원 톱니가 파여 있다.
struct ReceiptShape: Shape {

    /// 양옆 홈 중심들의 y(카드 맨 위 기준). 절취선마다 하나다.
    let perforationCenterYs: [CGFloat]

    /// 위만 둥근 사각형을 그리고, 홈과 톱니 자리의 원들을 모아 한 번에 빼낸다.
    func path(in rect: CGRect) -> Path {
        let outline = UnevenRoundedRectangle(
            topLeadingRadius: Layout.cornerRadius,
            topTrailingRadius: Layout.cornerRadius
        )
        .path(in: rect)

        var holes = Path()

        // 양옆 홈: 중심이 카드 가장자리(x = 왼쪽 끝, 오른쪽 끝)에 있는 원.
        for y in self.perforationCenterYs {
            for x in [rect.minX, rect.maxX] {
                holes.addEllipse(in: Self.circle(
                    center: CGPoint(x: x, y: rect.minY + y),
                    radius: Layout.notchRadius
                ))
            }
        }

        // 바닥 톱니: 중심이 바닥선에 있는 원.
        // 양 끝 최소 여백을 뺀 폭에 간격을 지키며 최대한 넣고, 남는 폭은 양쪽에 똑같이 나눈다.
        // 예) 너비 370: 쓸 수 있는 폭 338 → (338 - 14) / 27 = 12.x → 12 + 1 = 13개.
        let diameter = Layout.scallopRadius * 2
        let pitch = diameter + Layout.scallopGap
        let available = rect.width - Layout.scallopMinMargin * 2

        if available >= diameter {
            // 첫 원이 지름만큼 쓰고, 그 뒤 원은 하나당 pitch(지름 + 간격)씩 더 쓴다.
            let count = Int((available - diameter) / pitch) + 1
            let groupWidth = CGFloat(count - 1) * pitch + diameter
            let firstCenterX = rect.minX + (rect.width - groupWidth) / 2 + Layout.scallopRadius

            for index in 0 ..< count {
                let center = CGPoint(x: firstCenterX + CGFloat(index) * pitch, y: rect.maxY)
                holes.addEllipse(in: Self.circle(center: center, radius: Layout.scallopRadius))
            }
        }

        // 원들 중 카드 밖으로 나간 반쪽은 원래 빈 곳이라, 빼면 카드 안쪽 반원만 파인다.
        return outline.subtracting(holes)
    }

    /// `center`를 중심으로 하는 원이 들어갈 사각형.
    private static func circle(center: CGPoint, radius: CGFloat) -> CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }
}

// MARK: - Layout

/// 영수증 카드의 Figma 값. 카드와 외곽선이 같이 쓴다.
private enum Layout {

    static let cornerRadius: CGFloat = 24

    static let perforationHeight: CGFloat = 20
    static let notchRadius: CGFloat = 9.5

    static let scallopStripHeight: CGFloat = 16
    static let scallopRadius: CGFloat = 7
    static let scallopGap: CGFloat = 13
    static let scallopMinMargin: CGFloat = 16

    static let shadowOpacity: Double = 0.08
    static let shadowRadius: CGFloat = 2.5
    static let shadowY: CGFloat = 4
}

#Preview {
    ReceiptCard {
        Text("일일 지출 내역")
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.s16)

        Text("학식")
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.s16)

        VStack(alignment: .leading) {
            Text("수입")
            Text("월급")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.s16)
    }
    .padding(.s16)
    .background(.bgPrimary)
}
