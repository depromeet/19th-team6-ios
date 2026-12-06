import SwiftUI

import DesignSystem

// MARK: - ButtonPage

/// button, text_button, icon_button.
struct ButtonPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "button") {
                ForEach(DSButtonStyle.Variant.allCases, id: \.self) { variant in
                    Button("버튼") {}
                        .buttonStyle(.ds(variant))
                    Button("버튼") {}
                        .buttonStyle(.ds(variant))
                        .disabled(true)
                }
                HStack(spacing: .s8) {
                    Button("Hug") {}
                        .buttonStyle(.ds(.primary, width: .hug))
                    Button("Hug") {}
                        .buttonStyle(.ds(.secondary, width: .hug))
                }
            }
            DemoSection(title: "text_button") {
                ForEach(DSTextButtonStyle.Size.allCases, id: \.self) { size in
                    HStack(spacing: .s24) {
                        Button("텍스트") {}
                            .buttonStyle(.dsText(size))
                        Button("텍스트") {}
                            .buttonStyle(.dsText(size, isActive: true))
                    }
                    .padding(.horizontal, .s8)
                }
            }
            DemoSection(title: "icon_button") {
                HStack(spacing: .s16) {
                    IconButton(.close, accessibilityLabel: "닫기") {}
                    IconButton(.more, size: .small, accessibilityLabel: "더보기") {}
                }
            }
        }
    }
}

// MARK: - SelectionPage

/// check_box, switch, segmented_control.
struct SelectionPage: View {

    /// 체크박스 상태.
    @State private var isChecked = true

    /// 스위치 상태.
    @State private var isSwitchOn = true

    /// 작은 세그먼트 선택.
    @State private var smallSegment = "주"

    /// 큰 세그먼트 선택.
    @State private var largeSegment = "지출"

    var body: some View {
        DemoPage {
            DemoSection(title: "check_box") {
                Toggle("자동으로 기록하기", isOn: self.$isChecked)
                    .toggleStyle(.dsCheckBox)
            }
            DemoSection(title: "switch") {
                Toggle("알림 받기", isOn: self.$isSwitchOn)
                    .toggleStyle(.dsSwitch)
            }
            DemoSection(title: "segmented_control") {
                SegmentedControl(selection: self.$smallSegment, options: ["주", "월"], size: .small) { $0 }
                SegmentedControl(selection: self.$largeSegment, options: ["지출", "수입", "이체"], size: .large) { $0 }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SelectionPage()
    }
}

// MARK: - CharacterPage

/// character_thumbnail. 크기 3종 × 배경 2종.
struct CharacterPage: View {

    var body: some View {
        DemoPage {
            ForEach(CharacterThumbnail.Background.allCases, id: \.self) { background in
                DemoSection(title: String(describing: background)) {
                    HStack(alignment: .bottom, spacing: .s16) {
                        ForEach(CharacterThumbnail.Size.allCases, id: \.self) { size in
                            CharacterThumbnail(size: size, background: background)
                        }
                    }
                    .padding(.s8)
                    .background(.bgSecondary)
                }
            }
        }
    }
}
