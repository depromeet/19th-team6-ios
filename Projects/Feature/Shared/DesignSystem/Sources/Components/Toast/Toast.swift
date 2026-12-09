import SwiftUI

// MARK: - Toast

/// 화면 아래에 잠깐 떴다가 사라지는 안내.
///
/// ```swift
/// @State private var toastMessage: String?
///
/// content
///     .dsToast(self.$toastMessage)
///
/// self.toastMessage = "내역을 기록했어요"
/// ```
public extension View {

    /// `message`에 글자를 넣으면 토스트를 띄우고, 2초 뒤 `nil`로 돌려놓으며 사라진다.
    /// `bottomPadding`은 탭바처럼 아래를 가리는 것 위로 올릴 때 쓴다.
    func dsToast(_ message: Binding<String?>, bottomPadding: CGFloat = 16) -> some View {
        modifier(ToastModifier(message: message, bottomPadding: bottomPadding))
    }
}

// MARK: - ToastModifier

/// `dsToast(_:bottomPadding:)`이 쓰는 모디파이어.
private struct ToastModifier: ViewModifier {

    /// 띄울 글자. 사라지면 `nil`.
    @Binding var message: String?

    /// 아래 여백.
    let bottomPadding: CGFloat

    /// 지금 보이는 글자. 사라지는 동안에도 글자를 남겨 두려고 따로 든다.
    @State private var visibleMessage: String?

    /// 토스트가 보이는지.
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let visibleMessage = self.visibleMessage {
                    ToastView(message: visibleMessage)
                        .opacity(self.isVisible ? 1 : 0)
                        .offset(y: self.isVisible ? 0 : 8)
                        .padding(.bottom, self.bottomPadding)
                        .allowsHitTesting(false)
                }
            }
            .task(id: self.message) {
                guard let message = self.message else {
                    return
                }

                self.visibleMessage = message
                self.isVisible = false
                withAnimation(Motion.toastIn.animation) {
                    self.isVisible = true
                }

                try? await Task.sleep(for: .milliseconds(500) + Motion.toastHoldDuration)
                guard !Task.isCancelled else {
                    return
                }

                withAnimation(Motion.toastOut.animation) {
                    self.isVisible = false
                }

                try? await Task.sleep(for: .milliseconds(250))
                guard !Task.isCancelled else {
                    return
                }

                self.visibleMessage = nil
                self.message = nil
            }
    }
}

// MARK: - ToastView

/// 토스트 모양. 체크 아이콘과 글자.
private struct ToastView: View {

    /// 보여 줄 글자.
    let message: String

    var body: some View {
        HStack(spacing: .s8) {
            IconView(.checkCircleFill, size: .s20)
                .foregroundStyle(.textIconPrimaryWt)

            Text(self.message)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryWt)
                .lineLimit(1)
        }
        .padding(.horizontal, .s20)
        .padding(.vertical, .s12)
        .background(Capsule().fill(Color.brand800))
    }
}

#Preview {
    Color.bgPrimary
        .dsToast(.constant("3개 내역을 기록했어요"))
}
