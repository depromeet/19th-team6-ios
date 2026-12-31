import SwiftUI

import DesignSystem

// MARK: - LoadFailureView

/// 처음부터 불러오지 못했을 때 내용 대신 보이는 안내와 다시 시도 버튼. 모든 화면이 같은 문구를 쓴다.
///
/// ```swift
/// case .failed:
///     LoadFailureView { await self.viewModel.reload() }
/// ```
public struct LoadFailureView: View {

    /// "다시 시도"를 누르면 할 조회.
    let onRetry: @MainActor () async -> Void

    /// 다시 시도할 때 할 조회를 받아 만든다.
    public init(onRetry: @escaping @MainActor () async -> Void) {
        self.onRetry = onRetry
    }

    /// 뷰 본문.
    public var body: some View {
        EmptyStateView(
            character: .stop,
            title: "인터넷 연결이 원활하지 않아요",
            description: "연결 상태를 확인하고 다시 시도해 주세요"
        ) {
            Button("다시 시도") {
                Task { await self.onRetry() }
            }
        }
    }
}

#Preview {
    LoadFailureView {}
}
