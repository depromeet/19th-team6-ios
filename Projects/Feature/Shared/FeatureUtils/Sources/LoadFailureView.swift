import SwiftUI

import DesignSystem

// MARK: - LoadFailureView

/// 처음부터 불러오지 못했을 때 내용 대신 보이는 안내와 다시 시도 버튼. 문구는 실패한 이유에 따라 정해진다.
///
/// ```swift
/// case let .failed(reason):
///     LoadFailureView(reason: reason) { await self.viewModel.reload() }
/// ```
public struct LoadFailureView: View {

    /// 불러오지 못한 이유. 안내 문구를 정한다.
    let reason: FailureReason

    /// "다시 시도"를 누르면 할 조회.
    let onRetry: @MainActor () async -> Void

    /// 실패한 이유와 다시 시도할 때 할 조회를 받아 만든다. 이유를 구분하지 않는 화면은 `reason`을 생략한다.
    public init(reason: FailureReason = .unavailable, onRetry: @escaping @MainActor () async -> Void) {
        self.reason = reason
        self.onRetry = onRetry
    }

    /// 뷰 본문.
    public var body: some View {
        EmptyStateView(character: .stop, title: self.title, description: self.description) {
            Button("다시 시도") {
                Task { await self.onRetry() }
            }
        }
    }

    /// 무엇이 문제인지 알리는 문구.
    private var title: String {
        switch self.reason {
        case .disconnected: "인터넷 연결이 원활하지 않아요"
        // TODO: 피그마에 없는 임시 문구다. 서버 오류 화면이 정해지면 바꾼다.
        case .unavailable: "불러오지 못했어요"
        }
    }

    /// 무엇을 하면 되는지 알리는 문구.
    private var description: String {
        switch self.reason {
        case .disconnected: "연결 상태를 확인하고 다시 시도해 주세요"
        case .unavailable: "잠시 후 다시 시도해 주세요"
        }
    }
}

#Preview {
    VStack(spacing: .s64) {
        LoadFailureView(reason: .disconnected) {}
        LoadFailureView(reason: .unavailable) {}
    }
}
