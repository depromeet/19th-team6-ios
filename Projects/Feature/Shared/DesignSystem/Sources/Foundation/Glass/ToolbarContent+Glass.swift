import SwiftUI

public extension ToolbarContent {

    /// iOS 26 이상에서 시스템이 툴바 항목 뒤에 까는 Liquid Glass를 없앤다. 미만에서는 원래 배경이 없어 그대로 둔다.
    ///
    /// ```swift
    /// ToolbarItem(placement: .topBarLeading) {
    ///     IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기") { dismiss() }
    /// }
    /// .dsGlassHidden()
    /// ```
    @ToolbarContentBuilder
    func dsGlassHidden() -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            self.sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}
