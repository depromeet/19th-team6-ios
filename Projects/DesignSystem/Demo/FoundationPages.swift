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
            ("textIconTertiary", .textIconTertiary)
        ]),
        ("bg", [
            ("bgWt", .bgWt),
            ("bgPrimary", .bgPrimary),
            ("bgSecondary", .bgSecondary),
            ("bgTertiary", .bgTertiary),
            ("bgDisabled", .bgDisabled)
        ]),
        ("border", [
            ("borderDefault", .borderDefault),
            ("borderSubtle", .borderSubtle)
        ]),
        ("brand", [
            ("brand50", .brand50),
            ("brand100", .brand100),
            ("brand500", .brand500),
            ("brand600", .brand600),
            ("brand700", .brand700)
        ])
    ]

    var body: some View {
        DemoPage {
            ForEach(self.groups, id: \.title) { group in
                DemoSection(title: group.title) {
                    ForEach(group.colors, id: \.name) { item in
                        HStack(spacing: Space.s12) {
                            RoundedRectangle(cornerRadius: Radius.r8)
                                .fill(item.color)
                                .overlay {
                                    RoundedRectangle(cornerRadius: Radius.r8)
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
                VStack(alignment: .leading, spacing: Space.s4) {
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

    /// 간격 토큰 이름과 값.
    private let spaces: [(name: String, value: CGFloat)] = [
        ("s2", Space.s2), ("s4", Space.s4), ("s6", Space.s6), ("s8", Space.s8), ("s12", Space.s12),
        ("s16", Space.s16), ("s20", Space.s20), ("s24", Space.s24), ("s32", Space.s32), ("s64", Space.s64)
    ]

    /// 모서리 토큰 이름과 값.
    private let radii: [(name: String, value: CGFloat)] = [
        ("r8", Radius.r8), ("r12", Radius.r12), ("r20", Radius.r20), ("r24", Radius.r24)
    ]

    var body: some View {
        DemoPage {
            DemoSection(title: "Space") {
                ForEach(self.spaces, id: \.name) { item in
                    HStack(spacing: Space.s12) {
                        Text(item.name)
                            .typography(.caption1, weight: .medium)
                            .frame(minWidth: 40, alignment: .leading)
                        Rectangle()
                            .fill(.brand500)
                            .frame(width: item.value, height: Space.s16)
                    }
                }
            }
            DemoSection(title: "Radius") {
                HStack(spacing: Space.s12) {
                    ForEach(self.radii, id: \.name) { item in
                        VStack(spacing: Space.s4) {
                            RoundedRectangle(cornerRadius: item.value)
                                .fill(.brand100)
                                .frame(width: 64, height: 64)
                            Text(item.name)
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
    private let columns = [GridItem(.adaptive(minimum: 72), spacing: Space.s8)]

    var body: some View {
        DemoPage {
            DemoSection(title: "크기") {
                HStack(alignment: .bottom, spacing: Space.s8) {
                    ForEach(IconSize.allCases, id: \.self) { size in
                        IconView(.bell, size: size)
                    }
                }
                .foregroundStyle(.textIconPrimaryBk)
            }
            DemoSection(title: "UI") {
                LazyVGrid(columns: self.columns, spacing: Space.s16) {
                    ForEach(Icon.allCases, id: \.self) { icon in
                        self.cell(name: String(describing: icon)) {
                            IconView(icon, size: .s24)
                        }
                    }
                }
                .foregroundStyle(.textIconPrimaryBk)
            }
            DemoSection(title: "카테고리") {
                LazyVGrid(columns: self.columns, spacing: Space.s16) {
                    ForEach(CategoryIcon.allCases, id: \.self) { icon in
                        self.cell(name: String(describing: icon)) {
                            IconView(icon, size: .s32)
                        }
                    }
                }
            }
        }
    }

    /// 아이콘 하나와 이름.
    private func cell(name: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(spacing: Space.s4) {
            icon()
            Text(name)
                .typography(.caption3, weight: .regular)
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

    /// 토스트 문구.
    @State private var toastMessage: String?

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DemoPage {
            Text(self.reduceMotion ? "동작 줄이기가 켜져 있어 모두 즉시 바뀝니다." : "동작 줄이기가 꺼져 있습니다.")
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconSecondary)
            DemoSection(title: "A · 눌림 줄어듦 (press 80ms / 160ms)") {
                Button("길게 눌러 보세요") {}
                    .buttonStyle(.ds(.primary))
                LinkCard(title: "https://moongchi.app") {}
            }
            DemoSection(title: "B · 눌림 하이라이트") {
                HStack(spacing: Space.s24) {
                    Button("텍스트 버튼") {}
                        .buttonStyle(.dsText(.medium))
                    IconButton(.more, accessibilityLabel: "더보기") {}
                }
            }
            DemoSection(title: "C · 토글 (150ms)") {
                Toggle("체크박스", isOn: self.$isChecked)
                    .toggleStyle(.dsCheckBox)
                Toggle("스위치", isOn: self.$isSwitchOn)
                    .toggleStyle(.dsSwitch)
            }
            DemoSection(title: "D · 슬라이드 (250ms)") {
                SegmentedControl(selection: self.$segment, options: ["지출", "수입", "이체"], size: .large) { $0 }
            }
            DemoSection(title: "토스트 (200 + 300ms, 2초 머문 뒤 250ms)") {
                Button("토스트 띄우기") { self.toastMessage = "살까말까를 올렸어요" }
                    .buttonStyle(.ds(.secondary))
            }
        }
        .toast(message: self.$toastMessage)
    }
}

#Preview {
    NavigationStack {
        MotionPage()
    }
}
