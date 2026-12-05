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
                HStack(spacing: Space.s8) {
                    Button("Hug") {}
                        .buttonStyle(.ds(.primary, width: .hug))
                    Button("Hug") {}
                        .buttonStyle(.ds(.secondary, width: .hug))
                }
            }
            DemoSection(title: "text_button") {
                ForEach(DSTextButtonStyle.Size.allCases, id: \.self) { size in
                    HStack(spacing: Space.s24) {
                        Button("텍스트") {}
                            .buttonStyle(.dsText(size))
                        Button("텍스트") {}
                            .buttonStyle(.dsText(size, isActive: true))
                    }
                    .padding(.horizontal, Space.s8)
                }
            }
            DemoSection(title: "icon_button") {
                HStack(spacing: Space.s16) {
                    IconButton(.close, accessibilityLabel: "닫기") {}
                    IconButton(.more, size: .small, accessibilityLabel: "더보기") {}
                }
            }
        }
    }
}

// MARK: - SelectionPage

/// check_box, radio, switch, segmented_control.
struct SelectionPage: View {

    /// 체크박스 상태.
    @State private var isChecked = true

    /// 라디오로 고른 값.
    @State private var radioSelection = 0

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
            DemoSection(title: "radio") {
                ForEach(0 ..< 3, id: \.self) { index in
                    Toggle("선택지 \(index + 1)", isOn: Binding(
                        get: { self.radioSelection == index },
                        set: { if $0 { self.radioSelection = index } }
                    ))
                    .toggleStyle(.dsRadio)
                }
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

// MARK: - InputPage

/// input_box 네 종류.
struct InputPage: View {

    /// 글자 입력값.
    @State private var text = ""

    /// 금액 입력값.
    @State private var amount: Int? = 12000

    var body: some View {
        DemoPage {
            DemoSection(title: "text") {
                InputBox(text: self.$text, placeholder: "내용을 입력해 주세요")
            }
            DemoSection(title: "value") {
                ValueInputBox(value: self.$amount, placeholder: "0")
            }
            DemoSection(title: "category") {
                CategoryInputBox(icon: .food, title: "식비") {}
                CategoryInputBox(icon: nil, title: "카테고리를 골라 주세요") {}
            }
            DemoSection(title: "date") {
                DateInputBox(date: .now) {}
            }
        }
    }
}

// MARK: - ListAndCardPage

/// scope_row, link_card, link_card_small.
struct ListAndCardPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "scope_row") {
                ScopeRow(title: "친구에게 공개") {}
            }
            DemoSection(title: "link_card") {
                LinkCard(title: "https://www.musinsa.com/products/1234567890") {}
            }
            DemoSection(title: "link_card_small") {
                LinkCard(title: "musinsa.com", size: .small) {}
            }
        }
    }
}

// MARK: - FeedbackPage

/// toast, dialog, status_badge.
struct FeedbackPage: View {

    /// 토스트 문구.
    @State private var toastMessage: String?

    /// 확인 창을 띄울지.
    @State private var isDialogPresented = false

    var body: some View {
        DemoPage {
            DemoSection(title: "toast") {
                Toast("살까말까를 올렸어요")
                Button("토스트 띄우기") { self.toastMessage = "살까말까를 올렸어요" }
                    .buttonStyle(.ds(.secondary))
            }
            DemoSection(title: "dialog") {
                Button("확인 창 띄우기") { self.isDialogPresented = true }
                    .buttonStyle(.ds(.secondary))
            }
            DemoSection(title: "status_badge") {
                HStack(spacing: Space.s8) {
                    ForEach(StatusBadge.Status.allCases, id: \.self) { status in
                        StatusBadge(status)
                    }
                    StatusBadge(.purchased, label: "B 구매함")
                }
            }
        }
        .toast(message: self.$toastMessage)
        .dsDialog(
            isPresented: self.$isDialogPresented,
            title: "기록을 삭제할까요?",
            message: "삭제한 기록은 되돌릴 수 없어요.",
            confirmTitle: "삭제",
            onConfirm: {}
        )
    }
}

#Preview {
    NavigationStack {
        FeedbackPage()
    }
}
