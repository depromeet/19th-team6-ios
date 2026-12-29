import SwiftUI

import DesignSystem

// TODO: 로딩과 실패 디자인이 나오면 교체하기

// MARK: - LoadingNotice

/// 처음 불러오는 동안 목록 자리에 보이는 안내.
struct LoadingNotice: View {

    var body: some View {
        Text("불러오는 중이에요")
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }
}

// MARK: - LoadFailureNotice

/// 불러오지 못했을 때 목록 자리에 보이는 안내와 다시 시도 버튼.
struct LoadFailureNotice: View {

    /// 무엇을 불러오지 못했는지 알리는 문구.
    let message: String

    /// "다시 시도"를 누르면 부른다.
    let onRetry: () -> Void

    var body: some View {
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
