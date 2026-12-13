import SwiftUI

// MARK: - ShowToastAction

/// View가 토스트를 띄울 때 부르는 함수. 토스트 목록을 들고 있는 쪽(App)이 "목록에 추가"를 넣어 Environment로 내려 준다.
///
/// ```swift
/// @Environment(\.showToast) private var showToast
///
/// self.showToast("내역을 기록했어요")
/// ```
public struct ShowToastAction: Sendable {

    /// 문구를 받아 토스트 목록에 넣는 일.
    private let handler: @MainActor @Sendable (String) -> Void

    /// 문구를 받았을 때 할 일로 만든다.
    public init(_ handler: @escaping @MainActor @Sendable (String) -> Void) {
        self.handler = handler
    }

    /// 토스트를 띄운다.
    @MainActor
    public func callAsFunction(_ message: String) {
        self.handler(message)
    }
}

public extension EnvironmentValues {

    /// 토스트를 띄우는 함수. 넣어 주지 않았으면(데모, 프리뷰 등) 아무것도 하지 않는다.
    @Entry var showToast = ShowToastAction { _ in }
}
