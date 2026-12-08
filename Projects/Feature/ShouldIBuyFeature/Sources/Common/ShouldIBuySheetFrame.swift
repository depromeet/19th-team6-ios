import SwiftUI

// MARK: - ShouldIBuySheetFrame

/// 작성 시트의 공통 제목, 닫기, 확인 버튼을 제공합니다.
@MainActor
struct ShouldIBuySheetFrame<Content: View> {

    /// 시트 제목입니다.
    let title: String

    /// 하단 확인 버튼 제목입니다.
    let actionTitle: String

    /// 하단 확인 버튼의 비활성화 여부입니다.
    let isActionDisabled: Bool

    /// 하단 확인 버튼을 눌렀을 때 실행합니다.
    let action: () -> Void

    /// 시트에 표시할 입력 내용입니다.
    let content: Content

    /// 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 공통 레이아웃에 입력 내용과 동작을 연결합니다.
    init(
        title: String,
        actionTitle: String,
        isActionDisabled: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.isActionDisabled = isActionDisabled
        self.action = action
        self.content = content()
    }
}

// MARK: - View

extension ShouldIBuySheetFrame: View {

    /// 세로로 스크롤할 수 있는 시트입니다.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(self.title)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    self.dismiss()
                } label: {
                    Image("ShouldIBuyClose")
                }
                .accessibilityLabel("닫기")
                .buttonStyle(.plain)
                .padding(8)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    self.content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: self.action) {
                Text(self.actionTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .disabled(self.isActionDisabled)
        }
        .padding(16)
    }
}
