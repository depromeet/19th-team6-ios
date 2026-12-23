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

    /// 입력 중이라 도구 줄을 펼쳤는지. 입력칸에 커서가 있으면 `true`다.
    private var isExpanded: Bool {
        self.isFocused.wrappedValue
    }

    /// 뷰 본문. 입력을 시작하면 위로 늘어나며 도구 줄이 나타나고, 사진 아이콘이 도구 줄로 내려간다.
    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: self.isExpanded ? Space.s12.rawValue : 0) {
                TextField("댓글을 입력해주세요", text: self.$text, axis: .vertical)
                    .typography(.body3)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1 ... Constants.maxLines)
                    .focused(self.isFocused)
                self.tools
            }
            .padding(.top, self.isExpanded ? .s6 : .s8)
            .padding(.trailing, .s8)
            .padding(.bottom, .s8)
            .padding(.leading, self.isExpanded ? 0 : Constants.photoIconSlotWidth)
            self.sendButton
        }
        .padding(.leading, .s16)
        .padding(.trailing, .s8)
        .padding(.vertical, .s8)
        .overlay(alignment: .bottomLeading) {
            self.photoIcon
        }
        .background(Color.bgPrimary, in: .rect(cornerRadius: self.isExpanded ? .r12 : .r28))
        .dsAnimation(.expand, value: self.isExpanded)
        .padding(.horizontal, .s16)
        .padding(.vertical, .s12)
        .background(Color.bgWt)
    }

    /// 사진 아이콘. 접혀 있으면 입력칸 왼쪽 가운데에, 펼치면 도구 줄의 '사진' 앞자리에 작게 놓인다.
    /// 한 아이콘이 자리를 옮겨야 해서 도구 줄 밖에 겹쳐 그린다.
    private var photoIcon: some View {
        IconView(.image, size: self.isExpanded ? .s20 : .s24)
            .foregroundStyle(self.isExpanded ? .textIconSecondary : .textIconPrimaryBk)
            .padding(.leading, .s16)
            .padding(.bottom, self.isExpanded ? Constants.expandedPhotoIconBottom : Space.s16.rawValue)
            .allowsHitTesting(false)
    }

    /// 보내기 버튼. 글이 비어 있으면 회색이고 눌리지 않는다.
    private var sendButton: some View {
        Button(action: self.onSend) {
            IconView(.arrowUp, size: .s24)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(width: Constants.sendButtonSize, height: Constants.sendButtonSize)
                .background(self.canSend ? Color.brand600 : Color.bgDisabled, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .disabled(!self.canSend)
        .accessibilityLabel("댓글 보내기")
    }

    /// 사진과 공개 범위. 접혀 있으면 높이 0으로 숨고, 입력할 때 글 아래에 나타난다.
    /// 사진 아이콘 자리는 비워 두고 `photoIcon`이 그 위에 놓인다.
    private var tools: some View {
        HStack(spacing: .s12) {
            HStack(spacing: .s4) {
                Color.clear
                    .frame(width: Constants.toolIconSize, height: Constants.toolIconSize)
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
        .frame(height: self.isExpanded ? Constants.toolsHeight : 0, alignment: .top)
        .opacity(self.isExpanded ? 1 : 0)
        .clipped()
        .allowsHitTesting(self.isExpanded)
    }
}

// MARK: - Constants

/// 댓글 입력창의 Figma 값.
private enum Constants {

    static let sendButtonSize: CGFloat = 40
    static let maxLines = 4

    static let photoIconSlotWidth: CGFloat = 32
    static let expandedPhotoIconBottom: CGFloat = 18

    static let toolsHeight: CGFloat = 24
    static let toolIconSize: CGFloat = 20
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
