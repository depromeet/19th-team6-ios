import SwiftUI

import DesignSystem

// MARK: - FailureToast

/// ViewModel이 화면에 한 번 띄우게 하는 에러 토스트. 같은 실패가 이어져도 서로 다른 값이라 매번 뜬다.
public struct FailureToast: Equatable, Sendable {

    /// 같은 이유의 토스트를 구분하는 값.
    private let id = UUID()

    /// 알릴 실패.
    let reason: Reason

    /// 알릴 실패로 토스트를 만든다.
    public init(_ reason: Reason) {
        self.reason = reason
    }
}

// MARK: - FailureToast.Reason

public extension FailureToast {

    /// 에러 토스트로 알리는 실패. 문구가 달라진다.
    enum Reason: Sendable {

        /// 투표하지 못했다.
        case vote

        /// 댓글을 올리지 못했다.
        case postComment

        /// 그 밖의 실패. 다시 하면 될 수 있다.
        case temporary

        /// 토스트에 보이는 문구.
        var message: String {
            switch self {
            case .vote: "투표하지 못했어요"
            case .postComment: "댓글을 올리지 못했어요"
            case .temporary: "잠시 후 다시 시도해주세요"
            }
        }
    }
}

// MARK: - failureToast

public extension View {

    /// `toast`가 새 값으로 바뀔 때마다 에러 토스트를 띄운다.
    ///
    /// ```swift
    /// GroupHomeContent()
    ///     .failureToast(self.viewModel.failureToast)
    /// ```
    func failureToast(_ toast: FailureToast?) -> some View {
        modifier(FailureToastModifier(toast: toast))
    }
}

// MARK: - FailureToastModifier

/// `failureToast(_:)`가 쓰는 모디파이어.
private struct FailureToastModifier: ViewModifier {

    /// ViewModel이 마지막으로 알린 실패. 없으면 `nil`이다.
    let toast: FailureToast?

    /// 토스트를 띄우는 함수.
    @Environment(\.showToast) private var showToast

    func body(content: Content) -> some View {
        content
            .onChange(of: self.toast) { _, toast in
                guard let toast else { return }

                self.showToast(toast.reason.message, kind: .failure)
            }
    }
}
