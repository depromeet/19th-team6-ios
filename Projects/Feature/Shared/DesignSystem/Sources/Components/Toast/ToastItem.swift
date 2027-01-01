import Foundation

// MARK: - ToastItem

/// 토스트 하나. 앱 전체 토스트 목록(`[ToastItem]`)을 들고 있는 쪽이 만들어 넣고, `toastStack(_:)`이 다 보여 준 뒤 목록에서 뺀다.
public struct ToastItem: Identifiable, Equatable, Sendable {

    /// 목록 안에서 토스트를 구분하는 값.
    public let id: UUID

    /// 보여 줄 문구.
    public let message: String

    /// 보여 줄 문구로 토스트를 만든다.
    public init(message: String) {
        self.id = UUID()
        self.message = message
    }
}
