import SwiftUI

import DesignSystem

// TODO: 로딩과 실패 디자인이 나오면 교체하기

// MARK: - LoadingNotice

/// 처음 불러오는 동안 목록 자리에 보이는 안내.
///
/// ```swift
/// case .loading: LoadingNotice()
/// ```
public struct LoadingNotice: View {

    /// 안내를 만든다.
    public init() {}

    public var body: some View {
        Text("불러오는 중이에요")
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }
}

// MARK: - LoadFailureNotice

/// 불러오지 못했을 때 목록 자리에 보이는 안내와 다시 시도 버튼.
///
/// ```swift
/// case .failed: LoadFailureNotice(message: "카테고리를 불러오지 못했어요") { retry() }
/// ```
public struct LoadFailureNotice: View {

    /// 무엇을 불러오지 못했는지 알리는 문구.
    private let message: String

    /// "다시 시도"를 누르면 부른다.
    private let onRetry: () -> Void

    /// 안내를 만든다.
    public init(message: String, onRetry: @escaping () -> Void) {
        self.message = message
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: .s4) {
            Text(self.message)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)

            Button("다시 시도", action: self.onRetry)
                .buttonStyle(.dsText(.medium))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .s32)
    }
}

#Preview {
    VStack {
        LoadingNotice()
        LoadFailureNotice(message: "카테고리를 불러오지 못했어요") {}
    }
}
