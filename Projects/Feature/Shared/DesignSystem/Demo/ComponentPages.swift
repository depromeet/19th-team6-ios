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
            DemoSection(title: "직접 그린 버튼 (dsPlain)") {
                Button {} label: {
                    Text("눌러 보세요")
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                }
                .buttonStyle(.dsPlain)
            }
            DemoSection(title: "icon_button") {
                HStack(spacing: .s16) {
                    IconButton(.close, accessibilityLabel: "닫기") {}
                    IconButton(.more, touchSize: .small, accessibilityLabel: "더보기") {}
                }
            }
        }
    }
}

// MARK: - ToolbarPage

/// 뒤로 가기와 제목. 이 페이지의 내비게이션 바를 직접 바꿔서 보여 준다.
struct ToolbarPage: View {

    /// 뒤로 가기를 막았는지.
    @State private var isBackDisabled = false

    /// 화면을 닫는다.
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        DemoPage {
            DemoSection(title: "뒤로 가기와 제목") {
                Toggle("뒤로 가기 막기", isOn: self.$isBackDisabled)
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar(removing: .title)
        .toolbar {
            BackTitleToolbarItem(title: "화면 제목", isBackDisabled: self.isBackDisabled) {
                self.dismiss()
            }
        }
    }
}

// MARK: - SelectionPage

/// check_box, switch, segmented_control, filter_tabs.
struct SelectionPage: View {

    /// 체크박스 상태.
    @State private var isChecked = true

    /// 스위치 상태.
    @State private var isSwitchOn = true

    /// 작은 세그먼트 선택.
    @State private var smallSegment = "주"

    /// 큰 세그먼트 선택.
    @State private var largeSegment = "지출"

    /// 칩이 적은 필터 탭 선택.
    @State private var fewFilter = "전체"

    /// 칩이 넘치는 필터 탭 선택.
    @State private var manyFilter = "전체"

    /// 밑줄 탭 선택.
    @State private var underlineTab = "지출"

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
                SegmentedControl(selection: self.$smallSegment, options: ["주", "월"], size: .small, style: .brand) { $0 }
                SegmentedControl(selection: self.$largeSegment, options: ["지출", "수입", "이체"], size: .large) { $0 }
            }
            DemoSection(title: "filter_tabs") {
                FilterTabs(selection: self.$fewFilter, options: ["전체", "옵션 1"]) { $0 }
                FilterTabs(selection: self.$manyFilter, options: ["전체"] + (1 ... 8).map { "옵션 \($0)" }) { $0 }
            }
            DemoSection(title: "underline_tab") {
                UnderlineTabs(selection: self.$underlineTab, options: ["지출", "수입"]) { $0 }
            }
        }
    }
}

// MARK: - InputFieldPage

/// input_field. 글자 칸 둘과, 테두리만 붙인 금액 칸.
struct InputFieldPage: View {

    /// 글자 수를 보이는 칸의 글자.
    @State private var countedText = ""

    /// 글자 수를 숨긴 칸의 글자.
    @State private var text = ""

    /// 글자 수를 숨긴 칸에서 최대 글자 수를 넘긴 횟수.
    @State private var exceededCount = 0

    /// 금액 칸의 글자.
    @State private var amount = "4,500"

    /// 금액 칸이 키보드를 받았는지.
    @FocusState private var isAmountFocused: Bool

    var body: some View {
        DemoPage {
            DemoSection(title: "글자 수 보임, 최대 20자") {
                InputTextField("입력해 주세요", text: self.$countedText, limit: 20)
            }
            DemoSection(title: "글자 수 숨김, 최대 5자") {
                InputTextField("입력해 주세요", text: self.$text, limit: 5, showsCount: false) {
                    self.exceededCount += 1
                }
                Text("넘긴 횟수 \(self.exceededCount)")
                    .typography(.caption2)
            }
            DemoSection(title: "inputFieldStyle만 붙인 금액 칸") {
                HStack(spacing: .s2) {
                    TextField("0", text: self.$amount)
                        .keyboardType(.numberPad)
                        .focused(self.$isAmountFocused)
                    Text("원")
                }
                .typography(.body3, weight: .semibold)
                .inputFieldStyle(isFocused: self.isAmountFocused, showsClearButton: !self.amount.isEmpty) {
                    self.isAmountFocused = true
                } onClear: {
                    self.amount = ""
                }
            }
        }
    }
}

// MARK: - ScrollPage

/// 스크롤 끝 흐림. 맨 위와 맨 아래에서는 그쪽이 흐려지지 않는다.
struct ScrollPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "scrollEdgeFade") {
                ScrollView {
                    VStack(spacing: .s12) {
                        ForEach(1 ... 20, id: \.self) { Text("\($0)번째 줄").typography(.body3) }
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollEdgeFade()
                .frame(height: 240)
            }
        }
    }
}

// MARK: - ImagePage

/// 원격 이미지와 avatar. 주소가 없을 때의 기본 아이콘도 함께 본다.
struct ImagePage: View {

    /// 예시 이미지 주소.
    private let sampleURL = URL(string: "https://picsum.photos/seed/moongchi/400/400")

    var body: some View {
        DemoPage {
            DemoSection(title: "원격 이미지") {
                HStack(spacing: .s16) {
                    ForEach([self.sampleURL, nil], id: \.self) { url in
                        RemoteImageView(url: url)
                            .frame(width: 80, height: 80)
                            .clipShape(.rect(cornerRadius: .r12))
                    }
                }
            }
            DemoSection(title: "avatar") {
                ForEach([self.sampleURL, nil], id: \.self) { url in
                    HStack(spacing: .s16) {
                        ForEach(Avatar.Size.allCases, id: \.self) { size in
                            Avatar(url: url, size: size)
                        }
                    }
                }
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
            DemoSection(title: "눌리지 않는 결과") {
                VoteButtonGroup(
                    left: .init(title: "사", icon: .likeFill, count: 3),
                    right: .init(title: "사지마", icon: .dislikeFill, count: 1, tone: .red),
                    highlight: .only(.left),
                    showsCounts: true
                )
                VoteButtonGroup(
                    left: .init(title: "A", count: 2),
                    right: .init(title: "B", count: 2),
                    highlight: .none,
                    showsCounts: true
                )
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

    /// 예시 문구로 투표 버튼을 만든다. 고르기 전에는 득표 수를 숨긴다.
    func makeButtonGroup(
        leftCount: Int,
        rightCount: Int,
        selection: VoteButtonGroup.Side?,
        action: @escaping (VoteButtonGroup.Side) -> Void = { _ in }
    ) -> VoteButtonGroup {
        let isBuyOrNot = self == .buyOrNot
        return VoteButtonGroup(
            left: .init(title: isBuyOrNot ? "사" : "A", icon: isBuyOrNot ? .likeFill : nil, count: leftCount),
            right: .init(
                title: isBuyOrNot ? "사지마" : "B",
                icon: isBuyOrNot ? .dislikeFill : nil,
                count: rightCount,
                tone: isBuyOrNot ? .red : .green
            ),
            highlight: selection.map { .only($0) } ?? .both,
            showsCounts: selection != nil,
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

/// character_thumbnail(크기 3종 × 배경 2종)과 뭉치 포즈.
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
            DemoSection(title: "포즈") {
                ForEach(CharacterPose.allCases, id: \.self) { pose in
                    Image(character: pose)
                }
            }
        }
    }
}

// MARK: - TooltipPage

/// speech_tooltip. 문구 길이와 색별로 본다.
struct TooltipPage: View {

    var body: some View {
        DemoPage {
            DemoSection(title: "speech_tooltip") {
                SpeechTooltip("0%", color: .brand600)
                SpeechTooltip("43% 남음", color: .brand600)
                SpeechTooltip("16% 남음", color: .bgWarning, textColor: .textIconPrimaryBk)
                SpeechTooltip("12% 오버", color: .bgDanger)
                SpeechTooltip("목표를 설정해주세요", color: .bgBk)
            }
        }
    }
}

// MARK: - CardCarouselPage

/// card_carousel. 카드 수별로 넘겨 본다. 너비가 넓으면 두 장이 또렷하다.
struct CardCarouselPage: View {

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .s32) {
                ForEach([1, 2, 3, 8], id: \.self) { count in
                    VStack(alignment: .leading, spacing: .s16) {
                        Text("\(count)개")
                            .typography(.body3, weight: .semibold)
                            .padding(.horizontal, .s20)
                        CardCarouselSample(numbers: Array(0 ..< count))
                    }
                }
            }
            .padding(.vertical, .s20)
        }
        .background(.bgSecondary)
    }
}

// MARK: - CardCarouselSample

/// 넘겨 보는 캐러셀 하나와 지금 카드. 순서를 바꾸거나 첫 카드를 빼도 보던 카드에 머무는지 본다.
private struct CardCarouselSample: View {

    /// 카드 번호(0부터).
    @State var numbers: [Int]

    /// 지금 카드의 번호. 카드가 없으면 `nil`이다.
    @State private var selection: Int?

    var body: some View {
        VStack(spacing: .s12) {
            CardCarousel(self.numbers, id: \.self, selection: self.$selection) { number in
                SampleCarouselCard(number: number)
            }

            HStack(spacing: .s16) {
                Button("카드 \((self.selection ?? 0) + 1) / 첫 카드로") {
                    self.selection = self.numbers.first
                }
                Button("순서 뒤집기") {
                    self.numbers.reverse()
                }
                Button("첫 카드 빼기") {
                    self.numbers.removeFirst()
                }
                .disabled(self.numbers.count < 2)
            }
            .buttonStyle(.dsText(.medium))
        }
    }
}

// MARK: - SampleCarouselCard

/// 캐러셀에 넣어 보는 카드 내용. 모든 카드가 같은 높이다.
private struct SampleCarouselCard: View {

    /// 카드 번호(0부터).
    let number: Int

    /// 카드 안의 버튼을 누른 횟수.
    @State private var tapCount = 0

    var body: some View {
        VStack(alignment: .leading, spacing: .s12) {
            Rectangle()
                .fill(.brand200)
                .frame(height: 160)

            Text("카드 \(self.number + 1)")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .padding(.horizontal, .s16)

            Button("누른 횟수 \(self.tapCount)") {
                self.tapCount += 1
            }
            .buttonStyle(.ds(.secondary))
            .padding([.horizontal, .bottom], .s16)
        }
    }
}

#Preview("CardCarouselPage") {
    NavigationStack {
        CardCarouselPage()
    }
}

#Preview("VotePage") {
    NavigationStack {
        VotePage()
    }
}
