import SwiftUI
import UIKit

// MARK: - DSAlert

/// Figma `popup_*`. 화면 가운데 뜨는 확인 팝업. 제목, 설명과 취소 / 확인 버튼을 보인다.
/// 보통은 `dsAlert(isPresented:...)`로 띄우고, 이 뷰는 미리보기나 직접 배치할 때 쓴다.
///
/// ```swift
/// DSAlert(
///     title: "살까말까를 삭제할까요?",
///     message: "공유된 방 2곳에서 모두 삭제돼요",
///     confirmTitle: "삭제하기",
///     confirmVariant: .danger,
///     onCancel: {},
///     onConfirm: {}
/// )
/// ```
public struct DSAlert: View {

    /// 제목.
    private let title: String

    /// 제목 아래 설명.
    private let message: String

    /// 취소 버튼 글.
    private let cancelTitle: String

    /// 확인 버튼 글.
    private let confirmTitle: String

    /// 확인 버튼 모양. 되돌릴 수 없는 동작이면 `.danger`.
    private let confirmVariant: DSButtonStyle.Variant

    /// 취소를 눌렀을 때 할 일.
    private let onCancel: () -> Void

    /// 확인을 눌렀을 때 할 일.
    private let onConfirm: () -> Void

    /// 확인 팝업을 만든다.
    public init(
        title: String,
        message: String,
        cancelTitle: String = "취소",
        confirmTitle: String,
        confirmVariant: DSButtonStyle.Variant = .primary,
        onCancel: @escaping () -> Void,
        onConfirm: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.cancelTitle = cancelTitle
        self.confirmTitle = confirmTitle
        self.confirmVariant = confirmVariant
        self.onCancel = onCancel
        self.onConfirm = onConfirm
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .s24) {
            VStack(alignment: .leading, spacing: .s4) {
                Text(self.title)
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(self.message)
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
            }
            HStack(spacing: .s8) {
                Button(self.cancelTitle, action: self.onCancel)
                    .buttonStyle(.ds(.outlined))
                Button(self.confirmTitle, action: self.onConfirm)
                    .buttonStyle(.ds(self.confirmVariant))
            }
        }
        .padding(.s20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgWt, in: .rect(cornerRadius: .r24))
        .padding(.horizontal, .s24)
    }
}

// MARK: - dsAlert

public extension View {

    /// 화면 위에 어두운 배경과 함께 확인 팝업을 띄운다. 시스템 알럿처럼 올라오고 내려가는 움직임 없이, 그 자리에서 나타나고 사라진다.
    /// 취소를 누르면 `isPresented`를 `false`로 바꾸고, 확인을 누르면 `onConfirm`만 부른다.
    /// 팝업을 닫는 일은 부르는 쪽이 정한다(예: 삭제가 끝난 뒤).
    ///
    /// ```swift
    /// .dsAlert(
    ///     isPresented: $isPresentingDelete,
    ///     title: "살까말까를 삭제할까요?",
    ///     message: "공유된 방 2곳에서 모두 삭제돼요",
    ///     confirmTitle: "삭제하기",
    ///     confirmVariant: .danger
    /// ) {
    ///     Task { await delete() }
    /// }
    /// ```
    func dsAlert(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        cancelTitle: String = "취소",
        confirmTitle: String,
        confirmVariant: DSButtonStyle.Variant = .primary,
        onConfirm: @escaping () -> Void
    ) -> some View {
        self.background {
            DSAlertPresenter(
                isPresented: isPresented.wrappedValue,
                alert: DSAlert(
                    title: title,
                    message: message,
                    cancelTitle: cancelTitle,
                    confirmTitle: confirmTitle,
                    confirmVariant: confirmVariant,
                    onCancel: { isPresented.wrappedValue = false },
                    onConfirm: onConfirm
                )
            )
        }
    }
}

// MARK: - DSAlertPresenter

/// 알럿을 화면 맨 위에 모달로 띄우고 닫는다. 모달은 움직임 없이 붙이고 떼며, 나타남과 사라짐은 알럿이 직접 그린다.
/// 시트가 내려가는 중이면 다 내려간 뒤에 띄우므로, 시트를 닫으면서 같은 갱신에 알럿을 띄워도 된다.
/// `fullScreenCover`는 아래에서 올라오고 내려가는 움직임을 끌 수 없어서 UIKit으로 띄운다.
private struct DSAlertPresenter: UIViewControllerRepresentable {

    /// 알럿을 띄웠는지.
    let isPresented: Bool

    /// 보여 줄 알럿.
    let alert: DSAlert

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.isUserInteractionEnabled = false
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        context.coordinator.update(isPresented: self.isPresented, alert: self.alert, anchor: uiViewController)
    }

    static func dismantleUIViewController(_ uiViewController: UIViewController, coordinator: Coordinator) {
        coordinator.teardown()
    }
}

// MARK: - DSAlertPresenter.Coordinator

extension DSAlertPresenter {

    /// 띄운 모달과 나타남 상태를 들고, `isPresented`가 바뀔 때 띄우거나 닫는다.
    /// 맨 위 화면이 내려가는 중이면 시스템 알럿처럼 그 전환이 끝난 뒤에 띄운다.
    @MainActor
    final class Coordinator {

        /// 띄울 모달. 띄우기 전이거나 닫았으면 `nil`.
        private var host: UIHostingController<DSAlertContainer>?

        /// 모달을 화면에 붙였는지. 내려가는 화면을 기다리는 동안은 `false`다.
        private var isAttached = false

        /// 페이드가 끝나면 모달을 떼는 작업. 그사이 다시 띄우면 취소한다.
        private var closeTask: Task<Void, Never>?

        /// 알럿이 보이는 정도를 들고 있는 상태.
        private let appearance = DSAlertAppearance()

        /// 값이 바뀔 때마다 부른다. 띄워야 하는데 없으면 띄우고, 닫아야 하는데 있으면 닫는다.
        func update(isPresented: Bool, alert: DSAlert, anchor: UIViewController) {
            if isPresented {
                if let host = self.host {
                    host.rootView = DSAlertContainer(appearance: self.appearance, alert: alert)
                    if self.isAttached {
                        self.closeTask?.cancel()
                        self.appearance.isShown = true
                    }
                } else {
                    self.present(alert: alert, anchor: anchor)
                }
            } else if self.host != nil {
                self.close()
            }
        }

        /// 모달을 만들고, 지금 갱신이 끝난 뒤에 화면에 붙인다.
        /// 같은 갱신에서 SwiftUI가 시트를 내리기 시작하므로, 그 뒤에 맨 위 화면을 본다.
        private func present(alert: DSAlert, anchor: UIViewController) {
            let host = UIHostingController(rootView: DSAlertContainer(appearance: self.appearance, alert: alert))
            host.view.backgroundColor = .clear
            host.modalPresentationStyle = .overFullScreen
            self.host = host
            self.appearance.isShown = false
            Task {
                await self.attach(anchor: anchor)
            }
        }

        /// 맨 위 화면이 내려가는 중이면 끝나기를 기다린 뒤, 움직임 없이 모달을 붙이고 알럿이 나타나게 한다.
        /// 기다리는 사이에 닫혔거나 이미 붙였으면 아무것도 하지 않는다.
        private func attach(anchor: UIViewController) async {
            while let host = self.host, !self.isAttached, let top = Self.topController(from: anchor) {
                if let dismissing = top.presentedViewController {
                    await Self.waitForTransition(of: dismissing)
                    continue
                }

                self.isAttached = true
                top.present(host, animated: false) {
                    withAnimation(.easeOut(duration: Constants.appearDuration)) {
                        self.appearance.isShown = true
                    }
                }
                return
            }
        }

        /// 알럿이 사라진 뒤에 모달을 움직임 없이 뗀다. 아직 붙이기 전이면 띄우지 않고 끝낸다.
        private func close() {
            guard self.isAttached else {
                self.host = nil
                return
            }

            withAnimation(.easeIn(duration: Constants.disappearDuration)) {
                self.appearance.isShown = false
            }
            self.closeTask?.cancel()
            self.closeTask = Task {
                do {
                    try await Task.sleep(for: .seconds(Constants.disappearDuration))
                } catch {
                    return
                }

                self.host?.dismiss(animated: false)
                self.host = nil
                self.isAttached = false
            }
        }

        /// 뷰가 사라질 때 남은 모달을 바로 뗀다.
        func teardown() {
            self.closeTask?.cancel()
            if self.isAttached {
                self.host?.dismiss(animated: false)
            }
            self.host = nil
            self.isAttached = false
        }

        /// 내려가는 중인 화면의 전환이 끝나기를 기다린다. 전환 정보가 없으면 한 차례만 양보한다.
        private static func waitForTransition(of controller: UIViewController) async {
            guard let coordinator = controller.transitionCoordinator else {
                await Task.yield()
                return
            }

            await withCheckedContinuation { continuation in
                coordinator.animate(alongsideTransition: nil) { _ in
                    continuation.resume()
                }
            }
        }

        /// 내려가는 중이 아닌 화면 가운데 맨 위의 것. 이 위에 알럿을 붙인다.
        /// 이 화면의 `presentedViewController`가 남아 있으면 그것은 내려가는 중인 화면이다.
        private static func topController(from anchor: UIViewController) -> UIViewController? {
            var top = anchor.view.window?.rootViewController
            while let presented = top?.presentedViewController, !presented.isBeingDismissed {
                top = presented
            }
            return top
        }
    }
}

// MARK: - DSAlertAppearance

/// 알럿이 보이는지. 나타남과 사라짐 움직임이 이 값을 따라간다.
@MainActor
@Observable
private final class DSAlertAppearance {

    /// 알럿이 자리 잡고 보이는 상태인지.
    var isShown = false
}

// MARK: - DSAlertContainer

/// 어두운 배경과 알럿을 겹쳐 그린다. 나타날 때 살짝 커졌다 자리 잡으며 선명해지고, 사라질 때 흐려진다.
private struct DSAlertContainer: View {

    /// 알럿이 보이는 정도.
    fileprivate let appearance: DSAlertAppearance

    /// 보여 줄 알럿.
    fileprivate let alert: DSAlert

    /// 동작 줄이기가 켜져 있는지.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Figma `bg/dim_light`. 알럿 뒤에만 쓰는 값이라 토큰으로 올리지 않았다.
            Color.black.opacity(0.5)
                .opacity(self.appearance.isShown ? 1 : 0)
                .ignoresSafeArea()
            self.alert
                .scaleEffect(self.appearance.isShown || self.reduceMotion ? 1 : Constants.initialScale)
                .opacity(self.appearance.isShown ? 1 : 0)
        }
    }
}

// MARK: - Constants

/// 알럿 나타남과 사라짐 움직임의 값.
private enum Constants {

    static let initialScale: CGFloat = 1.1
    static let appearDuration: Double = 0.2
    static let disappearDuration: Double = 0.15
}

#Preview {
    ZStack {
        Color.black.opacity(0.5)
        VStack(spacing: .s24) {
            DSAlert(
                title: "살까말까를 삭제할까요?",
                message: "공유된 방 2곳에서 모두 삭제돼요",
                confirmTitle: "삭제하기",
                confirmVariant: .danger,
                onCancel: {},
                onConfirm: {}
            )
            DSAlert(
                title: "로그아웃할까요?",
                message: "다시 로그인하면 기록을 볼 수 있어요",
                confirmTitle: "로그아웃",
                onCancel: {},
                onConfirm: {}
            )
        }
    }
    .ignoresSafeArea()
}
