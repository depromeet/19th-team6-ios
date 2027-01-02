import SwiftUI

// MARK: - SpeechTooltip

/// Figma `speech_tooltip`. 캐릭터가 말하는 말풍선. 너비는 문구를 따라 늘어나고, 꼬리는 오른쪽 아래에 고정된다.
///
/// ```swift
/// SpeechTooltip("43% 남음", color: .brand600)
/// SpeechTooltip("16% 남음", color: .bgWarning, textColor: .textIconPrimaryBk)
/// ```
public struct SpeechTooltip: View {

    /// 말풍선에 넣을 한 줄 문구.
    private let text: String

    /// 말풍선과 꼬리의 색.
    private let color: Color

    /// 문구의 색.
    private let textColor: Color

    /// 말풍선을 만든다. 밝은 색이면 `textColor`에 어두운 색을 넘긴다.
    public init(_ text: String, color: Color, textColor: Color = .textIconPrimaryWt) {
        self.text = text
        self.color = color
        self.textColor = textColor
    }

    public var body: some View {
        Text(self.text)
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(self.textColor)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, .s8)
            .frame(height: Layout.bodyHeight)
            .background {
                // 양 끝의 거친 가장자리는 그대로 두고 가운데만 늘린다.
                Image(decorative: "speech_tooltip_body", bundle: .module)
                    .resizable(capInsets: EdgeInsets(
                        top: 0,
                        leading: Layout.edgeWidth,
                        bottom: 0,
                        trailing: Layout.edgeWidth
                    ))
                    .foregroundStyle(self.color)
            }
            .padding(.bottom, Layout.tailVisibleHeight)
            .background(alignment: .bottomTrailing) {
                Image(decorative: "speech_tooltip_tail", bundle: .module)
                    .foregroundStyle(self.color)
                    .padding(.trailing, Layout.tailTrailing)
            }
    }
}

// MARK: - Layout

/// 말풍선의 Figma 값.
private enum Layout {

    static let bodyHeight: CGFloat = 30
    static let edgeWidth: CGFloat = 8

    static let tailVisibleHeight: CGFloat = 7.4
    static let tailTrailing: CGFloat = 9.6
}

#Preview {
    VStack(alignment: .trailing, spacing: .s16) {
        SpeechTooltip("43% 남음", color: .brand600)
        SpeechTooltip("16% 남음", color: .bgWarning, textColor: .textIconPrimaryBk)
        SpeechTooltip("목표를 설정해 주세요", color: .bgBk)
    }
    .padding(.s20)
}
