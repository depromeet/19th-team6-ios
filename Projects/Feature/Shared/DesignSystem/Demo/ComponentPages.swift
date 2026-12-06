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

// MARK: - VotePage

/// 투표 버튼 두 개. 종류 2개와 상태별 모양, 눌러 보는 예시.
struct VotePage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "눌러 보기 (투표 · 취소 · 바꿔 투표)") {
                InteractiveVoteButton(kind: .buyOrNot)
                InteractiveVoteButton(kind: .choice)
            }
            ForEach(VoteButtonGroup.Kind.allCases, id: \.self) { kind in
                DemoSection(title: "\(kind == .buyOrNot ? "사 / 사지마" : "A / B") 상태별") {
                    VoteButtonGroup(kind: kind, leftCount: 0, rightCount: 0, selection: nil) { _ in }
                    VoteButtonGroup(kind: kind, leftCount: 3, rightCount: 1, selection: .left) { _ in }
                    VoteButtonGroup(kind: kind, leftCount: 1, rightCount: 3, selection: .right) { _ in }
                    VoteButtonGroup(kind: kind, leftCount: 5, rightCount: 0, selection: .left) { _ in }
                    VoteButtonGroup(kind: kind, leftCount: 0, rightCount: 5, selection: .right) { _ in }
                }
            }
        }
    }
}

// MARK: - InteractiveVoteButton

/// 눌러 보는 투표 버튼 하나. 종류마다 내 선택을 따로 가진다.
/// 투표 정책(투표 · 취소 · 바꿔 투표)은 데모 앱에서 직접 흉내 낸다.
private struct InteractiveVoteButton: View {

    /// 투표 종류.
    let kind: VoteButtonGroup.Kind

    /// 내 선택. 투표 전이면 `nil`.
    @State private var myChoice: VoteButtonGroup.Side?

    /// 내 표를 뺀 왼쪽 득표 수.
    private let othersLeft = 2

    /// 내 표를 뺀 오른쪽 득표 수.
    private let othersRight = 1

    var body: some View {
        VoteButtonGroup(
            kind: self.kind,
            leftCount: self.othersLeft + (self.myChoice == .left ? 1 : 0),
            rightCount: self.othersRight + (self.myChoice == .right ? 1 : 0),
            selection: self.myChoice
        ) { side in
            // 고른 쪽을 다시 누르면 취소, 다른 쪽을 누르면 바꿔 투표한다.
            self.myChoice = self.myChoice == side ? nil : side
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

#Preview("VotePage") {
    NavigationStack {
        VotePage()
    }
}
