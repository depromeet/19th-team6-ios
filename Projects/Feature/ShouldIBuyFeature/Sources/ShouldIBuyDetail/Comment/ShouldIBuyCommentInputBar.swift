import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentInputBar

/// 화면 아래에 고정되는 댓글 입력창. 글을 쓰고 공개 범위를 골라 보낸다.
/// 사진 버튼은 모양만 있고 눌리지 않는다.
struct ShouldIBuyCommentInputBar: View {

    /// 쓰고 있는 글.
    @Binding var text: String

    /// 고른 공개 범위.
    let visibility: ShouldIBuyComment.Visibility

    /// 보낼 수 있는지. 글이 비어 있으면 `false`다.
    let canSend: Bool

    /// 글 입력칸에 커서가 있는지. 바깥을 눌렀을 때 내릴 수 있게 화면이 들고 넘긴다.
    var isFocused: FocusState<Bool>.Binding

    /// 공개 범위를 눌렀을 때 할 일.
    let onToggleVisibility: () -> Void

    /// 보내기를 눌렀을 때 할 일.
    let onSend: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: .s8) {
            HStack(alignment: .center, spacing: .s8) {
                if !self.isFocused.wrappedValue {
                    IconView(.image, size: .s24)
                        .foregroundStyle(.textIconPrimaryBk)
                }
                TextField("댓글을 입력해주세요", text: self.$text, axis: .vertical)
                    .typography(.body3)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1...Constants.maxLines)
                    .focused(self.isFocused)
                    .frame(minHeight: Constants.fieldMinHeight)
                self.sendButton
            }
            if self.isFocused.wrappedValue {
                self.tools
            }
        }
        .padding(.leading, .s16)
        .padding(.trailing, .s8)
        .padding(.vertical, .s8)
        .background(Color.bgPrimary, in: .rect(cornerRadius: Constants.cornerRadius))
        .padding(.horizontal, .s16)
        .padding(.vertical, .s12)
        .background(Color.bgWt)
    }

    /// 보내기 버튼. 글이 비어 있으면 회색이고 눌리지 않는다.
    private var sendButton: some View {
        Button(action: self.onSend) {
            IconView(.arrowUp, size: .s24)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(width: Constants.sendButtonSize, height: Constants.sendButtonSize)
                .background(self.canSend ? Color.brand500 : Color.bgDisabled, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .disabled(!self.canSend)
        .accessibilityLabel("댓글 보내기")
    }

    /// 사진 아이콘과 공개 범위. 입력할 때 글 아래에 나타난다.
    private var tools: some View {
        HStack(spacing: .s12) {
            HStack(spacing: .s4) {
                IconView(.image, size: .s20)
                Text("사진")
            }
            Color.borderDefault
                .frame(width: Constants.dividerWidth, height: Constants.dividerHeight)
            Button(action: self.onToggleVisibility) {
                HStack(spacing: .s4) {
                    IconView(self.visibility == .everyone ? .unlock : .lock, size: .s20)
                    Text(self.visibility == .everyone ? "전체" : "멤버")
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .typography(.caption1, weight: .medium)
        .foregroundStyle(.textIconSecondary)
    }
}

// MARK: - Constant

/// 댓글 입력창의 Figma 값.
private enum Constants {

    static let cornerRadius: CGFloat = 28
    static let fieldMinHeight: CGFloat = 40
    static let sendButtonSize: CGFloat = 40
    static let maxLines = 4

    static let dividerWidth: CGFloat = 1
    static let dividerHeight: CGFloat = 12
}

#Preview {
    @Previewable @State var text = ""
    @Previewable @FocusState var isFocused: Bool
    ShouldIBuyCommentInputBar(
        text: $text,
        visibility: .everyone,
        canSend: !text.isEmpty,
        isFocused: $isFocused,
        onToggleVisibility: {},
        onSend: {}
    )
}
