import SwiftUI

import DesignSystem
import FoundationExtension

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

/// 투표 버튼.
struct VotePage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "눌러 보기") {
                InteractiveVoteButton(sample: .buyOrNot)
                InteractiveVoteButton(sample: .choice)
            }
            ForEach(VoteSample.allCases, id: \.self) { sample in
                DemoSection(title: "\(sample == .buyOrNot ? "사 / 사지마" : "A / B") 상태별") {
                    sample.makeButtonGroup(leftCount: 0, rightCount: 0, selection: nil)
                    sample.makeButtonGroup(leftCount: 3, rightCount: 1, selection: .left)
                    sample.makeButtonGroup(leftCount: 1, rightCount: 3, selection: .right)
                    sample.makeButtonGroup(leftCount: 5, rightCount: 0, selection: .left)
                    sample.makeButtonGroup(leftCount: 0, rightCount: 5, selection: .right)
                }
            }
        }
    }
}

// MARK: - VoteSample

/// 투표 버튼에 넣어 보는 내용 예시.
private enum VoteSample: CaseIterable {

    /// 사 / 사지마.
    case buyOrNot

    /// A / B.
    case choice

    /// 예시 문구로 투표 버튼을 만든다.
    func makeButtonGroup(
        leftCount: Int,
        rightCount: Int,
        selection: VoteButtonGroup.Side?,
        action: @escaping (VoteButtonGroup.Side) -> Void = { _ in }
    ) -> VoteButtonGroup {
        let isBuyOrNot = self == .buyOrNot
        return VoteButtonGroup(
            left: .init(title: isBuyOrNot ? "사" : "A", icon: isBuyOrNot ? .like : nil, count: leftCount),
            right: .init(
                title: isBuyOrNot ? "사지마" : "B",
                icon: isBuyOrNot ? .dislike : nil,
                count: rightCount,
                tone: isBuyOrNot ? .red : .green
            ),
            selection: selection,
            action: action
        )
    }
}

// MARK: - InteractiveVoteButton

/// 눌러 보는 투표 버튼.
private struct InteractiveVoteButton: View {

    /// 버튼 내용 예시.
    let sample: VoteSample

    /// 내 선택.
    @State private var myChoice: VoteButtonGroup.Side?

    /// 내 표를 뺀 왼쪽 득표 수.
    private let othersLeft = 2

    /// 내 표를 뺀 오른쪽 득표 수.
    private let othersRight = 1

    var body: some View {
        self.sample.makeButtonGroup(
            leftCount: self.othersLeft + (self.myChoice == .left ? 1 : 0),
            rightCount: self.othersRight + (self.myChoice == .right ? 1 : 0),
            selection: self.myChoice
        ) { side in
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

// MARK: - CardStackPage

/// card_stack. 카드 수와 루프 여부별로 넘겨 본다. 루프와 끝 처리는 데모가 맡는다.
struct CardStackPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "5개 / 루프") {
                CardStackSample(count: 5, loops: true)
            }
            DemoSection(title: "3개 / 끝에서 멈춤") {
                CardStackSample(count: 3, loops: false)
            }
            DemoSection(title: "2개 / 루프") {
                CardStackSample(count: 2, loops: true)
            }
            DemoSection(title: "1개") {
                CardStackSample(count: 1, loops: true)
            }
        }
    }
}

// MARK: - CardStackSample

/// 넘겨 보는 카드 스택 하나와 지금 인덱스.
private struct CardStackSample: View {

    /// 실제 카드 수.
    let count: Int

    /// 끝에서 반대쪽 끝으로 이어지는지.
    let loops: Bool

    /// 스택의 맨 앞 인덱스. 루프면 음수나 `count` 이상도 된다.
    @State private var index = 0

    var body: some View {
        VStack(spacing: .s12) {
            CardStackView(index: self.$index) { index in
                self.cardNumber(at: index).map { SampleStackCard(number: $0) }
            }

            Text("index \(self.index) / 카드 \((self.cardNumber(at: self.index) ?? 0) + 1)")
                .typography(.caption1)
                .foregroundStyle(.textIconSecondary)
        }
    }

    /// 인덱스 자리에 올 실제 카드 번호(0부터). 그 자리에 카드가 없으면 `nil`.
    /// 루프일 때 지금 인덱스에서 `count` 칸 이상 떨어진 자리는 같은 카드가 겹쳐 보이지 않게 `nil`로 둔다.
    private func cardNumber(at index: Int) -> Int? {
        if self.loops {
            guard abs(index - self.index) < self.count else { return nil }
            return Array(0 ..< self.count).loopedIndex(index)
        }
        return (0 ..< self.count).contains(index) ? index : nil
    }
}

// MARK: - SampleStackCard

/// 카드 스택에 넣어 보는 카드 내용. 모든 카드가 같은 높이다.
private struct SampleStackCard: View {

    /// 카드 번호(0부터).
    let number: Int

    var body: some View {
        VStack(alignment: .leading, spacing: .s12) {
            RoundedRectangle(cornerRadius: .r12)
                .fill(.bgSecondary)
                .frame(height: 160)

            Text("카드 \(self.number + 1)")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Text("샘플 카드")
                .typography(.caption1)
                .foregroundStyle(.textIconSecondary)

            Button("버튼") {}
                .buttonStyle(.ds(.secondary))
        }
        .padding(.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("CardStackPage") {
    NavigationStack {
        CardStackPage()
    }
}

#Preview("VotePage") {
    NavigationStack {
        VotePage()
    }
}
