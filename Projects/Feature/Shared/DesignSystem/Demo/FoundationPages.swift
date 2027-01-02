import SwiftUI

import DesignSystem

// MARK: - ColorPage

/// Semantic 색 목록.
struct ColorPage: View {

    /// 묶음별 색 이름과 값.
    private let groups: [(title: String, colors: [(name: String, color: Color)])] = [
        ("text_icon", [
            ("textIconPrimaryBk", .textIconPrimaryBk),
            ("textIconPrimaryWt", .textIconPrimaryWt),
            ("textIconSecondary", .textIconSecondary),
            ("textIconTertiary", .textIconTertiary),
            ("textIconDanger", .textIconDanger),
            ("textIconWarning", .textIconWarning)
        ]),
        ("bg", [
            ("bgWt", .bgWt),
            ("bgPrimary", .bgPrimary),
            ("bgSecondary", .bgSecondary),
            ("bgTertiary", .bgTertiary),
            ("bgDisabled", .bgDisabled),
            ("bgDanger", .bgDanger),
            ("bgWarning", .bgWarning)
        ]),
        ("border", [
            ("borderDefault", .borderDefault),
            ("borderSubtle", .borderSubtle)
        ]),
        ("brand", [
            ("brand50", .brand50),
            ("brand100", .brand100),
            ("brand200", .brand200),
            ("brand500", .brand500),
            ("brand600", .brand600),
            ("brand700", .brand700),
            ("brand800", .brand800)
        ])
    ]

    var body: some View {
        DemoPage {
            ForEach(self.groups, id: \.title) { group in
                DemoSection(title: group.title) {
                    ForEach(group.colors, id: \.name) { item in
                        HStack(spacing: .s12) {
                            RoundedRectangle(cornerRadius: .r8)
                                .fill(item.color)
                                .overlay {
                                    RoundedRectangle(cornerRadius: .r8)
                                        .strokeBorder(.borderDefault, lineWidth: 1)
                                }
                                .frame(width: 44, height: 44)
                            Text(item.name)
                                .typography(.body3, weight: .medium)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - TypographyPage

/// 13단계 × 3굵기 타이포그래피. 배경색으로 줄 높이를 보여 준다.
struct TypographyPage: View {

    /// 고른 굵기.
    @State private var weight: FontWeight = .semibold

    var body: some View {
        DemoPage {
            SegmentedControl(selection: self.$weight, options: FontWeight.allCases, size: .large) { weight in
                switch weight {
                case .semibold: "SemiBold"
                case .medium: "Medium"
                case .regular: "Regular"
                }
            }
            ForEach(TypeScale.allCases, id: \.self) { scale in
                VStack(alignment: .leading, spacing: .s4) {
                    Text(String(describing: scale))
                        .typography(.caption2, weight: .medium)
                        .foregroundStyle(.textIconTertiary)
                    Text("뭉치 가계부 123")
                        .typography(scale, weight: self.weight)
                        .background(.brand50)
                }
            }
        }
    }
}

// MARK: - SpacingPage

/// 간격과 모서리 토큰.
struct SpacingPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "Space") {
                ForEach(Space.allCases, id: \.self) { item in
                    HStack(spacing: .s12) {
                        Text(String(describing: item))
                            .typography(.caption1, weight: .medium)
                            .frame(minWidth: 40, alignment: .leading)
                        Rectangle()
                            .fill(.brand500)
                            .frame(width: item.rawValue, height: Space.s16.rawValue)
                    }
                }
            }
            DemoSection(title: "Radius") {
                HStack(spacing: .s12) {
                    ForEach(Radius.allCases, id: \.self) { item in
                        VStack(spacing: .s4) {
                            RoundedRectangle(cornerRadius: item)
                                .fill(.brand100)
                                .frame(width: 64, height: 64)
                            Text(String(describing: item))
                                .typography(.caption1, weight: .medium)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - IconPage

/// 아이콘 목록과 크기 9종.
struct IconPage: View {

    /// 격자 열.
    private let columns = [GridItem(.adaptive(minimum: 72), spacing: Space.s8.rawValue)]

    var body: some View {
        DemoPage {
            DemoSection(title: "크기") {
                HStack(alignment: .bottom, spacing: .s8) {
                    ForEach(IconSize.allCases, id: \.self) { size in
                        IconView(.bell, size: size)
                    }
                }
                .foregroundStyle(.textIconPrimaryBk)
            }
            DemoSection(title: "UI") {
                LazyVGrid(columns: self.columns, spacing: Space.s16.rawValue) {
                    ForEach(Icon.allCases, id: \.self) { icon in
                        self.cell(name: String(describing: icon)) {
                            IconView(icon, size: .s24)
                                .background(icon == .apple ? Color.bgBk : Color.clear)
                        }
                    }
                }
                .foregroundStyle(.textIconPrimaryBk)
            }
            DemoSection(title: "로고와 캐릭터") {
                LazyVGrid(columns: self.columns, spacing: Space.s16.rawValue) {
                    BrandImage.wordmark.image.resizable().scaledToFit()
                    ForEach(CharacterPose.allCases, id: \.self) { pose in
                        Image(character: pose).resizable().scaledToFit()
                    }
                }
                .padding(.s8)
                .background(Color.bgBk)
            }
            DemoSection(title: "카테고리") {
                LazyVGrid(columns: self.columns, spacing: Space.s16.rawValue) {
                    ForEach(CategoryIcon.allCases, id: \.self) { icon in
                        self.cell(name: String(describing: icon)) {
                            CategoryIconBubble(icon)
                        }
                    }
                    self.cell(name: "고르기 전") {
                        CategoryIconBubble(nil)
                    }
                    self.cell(name: "작은 크기") {
                        CategoryIconBubble(.food, size: .small)
                    }
                }
            }
        }
    }

    /// 아이콘 하나와 이름.
    private func cell(name: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(spacing: .s4) {
            icon()
            Text(name)
                .typography(.caption3)
                .foregroundStyle(.textIconSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

// MARK: - MotionPage

/// 모션 패턴 A~D를 눌러 볼 수 있는 화면.
struct MotionPage: View {

    /// 체크 상태.
    @State private var isChecked = false

    /// 스위치 상태.
    @State private var isSwitchOn = false

    /// 세그먼트 선택.
    @State private var segment = "지출"

    /// 펼침 예시가 펼쳐졌는지.
    @State private var isExpanded = false

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DemoPage {
            Text(self.reduceMotion ? "동작 줄이기가 켜져 있어 모두 즉시 바뀝니다." : "동작 줄이기가 꺼져 있습니다.")
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconSecondary)
            DemoSection(title: "A · 눌림 흐려짐 (press 80ms / 160ms)") {
                Button("길게 눌러 보세요") {}
                    .buttonStyle(.ds(.primary))
                HStack(spacing: .s24) {
                    Button("텍스트 버튼") {}
                        .buttonStyle(.dsText(.medium))
                    IconButton(.more, accessibilityLabel: "더보기") {}
                }
            }
            DemoSection(title: "B · 토글 (150ms)") {
                Toggle("체크박스", isOn: self.$isChecked)
                    .toggleStyle(.dsCheckBox)
                Toggle("스위치", isOn: self.$isSwitchOn)
                    .toggleStyle(.dsSwitch)
            }
            DemoSection(title: "C · 슬라이드 (250ms)") {
                SegmentedControl(selection: self.$segment, options: ["지출", "수입", "이체"], size: .large) { $0 }
            }
            DemoSection(title: "D · 펼침 (250ms)") {
                Button {
                    self.isExpanded.toggle()
                } label: {
                    Color.bgPrimary
                        .frame(height: self.isExpanded ? 90 : 56)
                        .clipShape(.rect(cornerRadius: self.isExpanded ? .r12 : .r28))
                        .dsAnimation(.expand, value: self.isExpanded)
                }
                .buttonStyle(.dsPlain)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MotionPage()
    }
}

// MARK: - GlassPage

/// 디자이너 확인용 글래스 견본. iOS 26 이상에서는 글래스 종류별로, 미만에서는 대신 쓸 반투명 배경별로 같은 버튼을 보여 준다.
struct GlassPage: View {

    var body: some View {
        DemoPage {
            if #available(iOS 26.0, *) {
                self.header("iOS \(UIDevice.current.systemVersion) · Liquid Glass")
                ForEach(GlassSample.liquidGlass) { sample in
                    DemoSection(title: sample.title) {
                        self.stage(isClear: sample.isClear, tint: sample.tint, iconColor: sample.iconColor)
                    }
                }
            } else {
                self.header("iOS \(UIDevice.current.systemVersion) · 글래스 대신 반투명 배경")
                ForEach(FallbackSample.all) { sample in
                    DemoSection(title: sample.title) {
                        self.stage(fallback: sample.style, iconColor: sample.iconColor)
                    }
                }
            }
        }
    }

    /// 페이지 맨 위에 지금 OS를 적는다.
    private func header(_ text: String) -> some View {
        Text(text)
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
    }

    /// 줄무늬 배경 위에 텍스트 버튼과 `+` 버튼을 나란히 올리고, 두 버튼에 같은 `dsGlass` 값을 준다.
    private func stage(
        isClear: Bool = false,
        tint: Color? = nil,
        fallback: AnyShapeStyle = AnyShapeStyle(.ultraThinMaterial),
        iconColor: Color
    ) -> some View {
        ZStack {
            HStack(spacing: 0) {
                ForEach([Color.brand200, .bgWt, .brand500, .textIconPrimaryBk, .brand100], id: \.self) { color in
                    color
                }
            }
            HStack(spacing: .s16) {
                Button {} label: {
                    Text("텍스트 버튼")
                        .typography(.body2, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .padding(.horizontal, .s20)
                        .frame(height: Layout.capsuleHeight)
                }
                .dsGlass(isClear: isClear, tint: tint, isInteractive: true, fallbackBackground: fallback)
                Button {} label: {
                    IconView(.plus, size: .s28)
                        .foregroundStyle(iconColor)
                        .frame(width: Layout.circleSize, height: Layout.circleSize)
                }
                .dsGlass(in: .circle, isClear: isClear, tint: tint, isInteractive: true, fallbackBackground: fallback)
            }
        }
        .frame(height: Layout.stageHeight)
        .clipShape(RoundedRectangle(cornerRadius: .r12))
    }
}

// MARK: - GlassSample

/// iOS 26 이상에서 보여 줄 글래스 견본.
private struct GlassSample: Identifiable {

    /// 견본 이름.
    let title: String

    /// 투명한 글래스인지.
    let isClear: Bool

    /// 글래스에 입힐 색.
    let tint: Color?

    /// `+` 아이콘 색.
    let iconColor: Color

    var id: String {
        self.title
    }

    /// 보여 줄 견본 목록.
    static let liquidGlass: [GlassSample] = [
        GlassSample(title: "Regular", isClear: false, tint: nil, iconColor: .brand500),
        GlassSample(title: "Clear", isClear: true, tint: nil, iconColor: .brand500),
        GlassSample(title: "Regular + brand500", isClear: false, tint: .brand500, iconColor: .textIconPrimaryWt),
        GlassSample(title: "Clear + brand500", isClear: true, tint: .brand500, iconColor: .textIconPrimaryWt)
    ]
}

// MARK: - FallbackSample

/// iOS 26 미만에서 글래스 대신 보여 줄 배경 견본.
private struct FallbackSample: Identifiable {

    /// 견본 이름.
    let title: String

    /// 배경 스타일.
    let style: AnyShapeStyle

    /// `+` 아이콘 색.
    let iconColor: Color

    var id: String {
        self.title
    }

    /// 보여 줄 견본 목록.
    static let all: [FallbackSample] = [
        FallbackSample(title: "Ultra Thin Material", style: AnyShapeStyle(.ultraThinMaterial), iconColor: .brand500),
        FallbackSample(title: "Thin Material", style: AnyShapeStyle(.thinMaterial), iconColor: .brand500),
        FallbackSample(title: "Regular Material", style: AnyShapeStyle(.regularMaterial), iconColor: .brand500),
        FallbackSample(title: "Thick Material", style: AnyShapeStyle(.thickMaterial), iconColor: .brand500),
        FallbackSample(title: "brand500", style: AnyShapeStyle(.brand500), iconColor: .textIconPrimaryWt)
    ]
}

// MARK: - Layout

/// 글래스 데모의 크기.
private enum Layout {

    static let capsuleHeight: CGFloat = 44
    static let circleSize: CGFloat = 56
    static let stageHeight: CGFloat = 120
}

#Preview("Glass") {
    NavigationStack {
        GlassPage()
    }
}
