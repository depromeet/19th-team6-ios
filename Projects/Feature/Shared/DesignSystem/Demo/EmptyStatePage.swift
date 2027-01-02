import SwiftUI

import DesignSystem

// MARK: - EmptyStatePage

/// empty_state. 버튼이 있는 안내와 없는 안내.
struct EmptyStatePage: View {

    /// 뷰 본문.
    var body: some View {
        DemoPage {
            DemoSection(title: "버튼 있음") {
                EmptyStateView(
                    character: .stop,
                    title: "인터넷 연결이 원활하지 않아요",
                    description: "연결 상태를 확인하고 다시 시도해 주세요"
                ) {
                    Button("다시 시도") {}
                }
            }
            DemoSection(title: "버튼 없음") {
                EmptyStateView(character: .thinking, title: "아직 댓글이 없어요", description: "가장 먼저 의견을 남겨보세요")
            }
        }
    }
}

#Preview("EmptyStatePage") {
    NavigationStack {
        EmptyStatePage()
    }
}
