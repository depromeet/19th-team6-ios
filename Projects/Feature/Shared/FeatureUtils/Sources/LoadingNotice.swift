import SwiftUI

import DesignSystem

// TODO: 로딩 디자인이 나오면 교체하기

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

#Preview {
    LoadingNotice()
}
