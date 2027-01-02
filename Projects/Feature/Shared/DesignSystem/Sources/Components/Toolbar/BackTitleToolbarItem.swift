import SwiftUI

// MARK: - BackTitleToolbarItem

/// 내비게이션 바 왼쪽에 뒤로 가기 버튼과 화면 제목을 나란히 둔다.
/// 시스템 뒤로 가기 버튼이 같이 보이지 않게, 쓰는 화면에서 `navigationBarBackButtonHidden()`으로 숨긴다.
///
/// ```swift
/// content
///     .navigationBarTitleDisplayMode(.inline)
///     .navigationBarBackButtonHidden()
///     .toolbar {
///         BackTitleToolbarItem(title: "내 카테고리") { dismiss() }
///     }
/// ```
public struct BackTitleToolbarItem: ToolbarContent {

    /// 화면 제목.
    private let title: String

    /// 뒤로 가기를 막을지. 저장하는 중처럼 나가면 안 될 때 `true`다.
    private let isBackDisabled: Bool

    /// 뒤로 가기를 눌렀을 때 할 일.
    private let onBack: () -> Void

    /// 뒤로 가기와 제목을 만든다. 화면을 닫는 일은 `onBack`에서 직접 한다.
    public init(title: String, isBackDisabled: Bool = false, onBack: @escaping () -> Void) {
        self.title = title
        self.isBackDisabled = isBackDisabled
        self.onBack = onBack
    }

    public var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            HStack(spacing: .s8) {
                IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기", action: self.onBack)
                    .disabled(self.isBackDisabled)

                Text(self.title)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .dsGlassHidden()
    }
}

#Preview {
    NavigationStack {
        Color.bgWt
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                BackTitleToolbarItem(title: "내 카테고리") {}
            }
    }
}
