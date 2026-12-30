import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - VoteContentSection

/// 투표 질문과 필수 본문을 입력받는다.
struct VoteContentSection: View {

    /// 한 줄로 표시할 질문이다.
    @Binding var title: String
    /// 글자 수를 세는 본문이다.
    @Binding var content: String

    @State private var editingTitle = ""

    /// 입력창의 원문을 따로 관찰해 한도에 도달한 뒤에도 초과 문자를 제거한다.
    @State private var editingContent = ""

    /// 본문이 길면 입력 영역 안에서 스크롤한다.
    var body: some View {
        VStack(alignment: .leading, spacing: .s20) {
            TextField(
                "제목을 입력해주세요",
                text: self.$editingTitle,
                prompt: Text("제목을 입력해주세요").foregroundColor(.textIconTertiary)
            )
            .onChange(of: self.title, initial: true) { _, value in
                self.editingTitle = value
            }
            .onChange(of: self.editingTitle) { _, value in
                let limited = TextInputLimit.apply(value, previous: self.title, limit: VoteCreatePolicy.titleLimit)
                if value != limited { self.editingTitle = limited }
                if self.title != limited { self.title = limited }
            }
            .typography(.body2, weight: .semibold)
            VStack(alignment: .trailing, spacing: .s16) {
                TextField(
                    "고민되는 내용을 입력해주세요",
                    text: self.$editingContent,
                    prompt: Text("고민되는 내용을 입력해주세요").foregroundColor(.textIconTertiary),
                    axis: .vertical
                )
                .onChange(of: self.content, initial: true) { _, value in
                    if self.editingContent != value { self.editingContent = value }
                }
                .onChange(of: self.editingContent) { _, value in
                    let limited = TextInputLimit.apply(
                        value, previous: self.content, limit: VoteCreatePolicy.contentLimit
                    )
                    if value != limited { self.editingContent = limited }
                    if self.content != limited { self.content = limited }
                }
                .typography(.body3)
                .frame(height: Layout.contentHeight, alignment: .topLeading)
                Text("\(self.content.count)/\(VoteCreatePolicy.contentLimit)자")
                    .typography(.caption2).foregroundStyle(.textIconTertiary)
            }
        }.padding(.horizontal, .s20).padding(.top, .s20).padding(.bottom, .s16)
    }
}

// MARK: - Layout

/// 네 줄 분량을 확보한다.
private enum Layout {

    static let contentHeight: CGFloat = 96
}
