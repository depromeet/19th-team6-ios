import SwiftUI

// MARK: - Toast

/// Figma `toast`. 짧은 완료 알림. 화면에 띄울 때는 `.toast(message:)`를 쓴다.
public struct Toast: View {

    /// Figma 토스트 배경 rgba(14, 81, 80, 0.8). Figma 변수가 없어 이 컴포넌트 안에만 둔다.
    private static let background = Color(red: 14 / 255, green: 81 / 255, blue: 80 / 255).opacity(0.8)

    /// 보여 줄 문구.
    private let message: String

    /// 토스트를 만든다.
    public init(_ message: String) {
        self.message = message
    }

    public var body: some View {
        HStack(spacing: Space.s8) {
            IconView(.checkCircleFill, size: .s20)
            Text(self.message)
                .typography(.body3, weight: .medium)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(.textIconPrimaryWt)
        .padding(.leading, Space.s16)
        .padding(.trailing, Space.s20)
        .padding(.vertical, Space.s12)
        .background {
            Capsule()
                .fill(Self.background)
                .shadow(color: .black.opacity(0.02), radius: 7.5, y: 8)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - ToastPresenter

/// `.toast(message:)`가 쓰는 모디파이어. 등장 → 2초 머묾 → 퇴장 순서를 맡는다.
struct ToastPresenter: ViewModifier {

    /// 띄울 문구. 값이 들어오면 띄우고, 다 보여 준 뒤 `nil`로 되돌린다.
    @Binding var message: String?

    /// 지금 화면에 그리는 문구.
    @State private var visibleMessage: String?

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let visibleMessage {
                    Toast(visibleMessage)
                        .padding(.horizontal, Space.s20)
                        .padding(.bottom, Space.s12)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(y: Space.s8)),
                            removal: .opacity
                        ))
                }
            }
            .task(id: self.message) {
                await self.present()
            }
    }

    /// 문구 하나를 띄우고 내린다. 도중에 새 문구가 오면 작업이 취소되고 새 문구로 다시 시작한다.
    private func present() async {
        guard let message else { return }
        self.visibleMessage = nil
        withAnimation(Motion.toastIn.animation(reduceMotion: self.reduceMotion)) {
            self.visibleMessage = message
        }
        AccessibilityNotification.Announcement(message).post()
        // 등장(200ms 대기 + 300ms) 후 2초 머문다.
        do {
            try await Task.sleep(for: .milliseconds(500) + Motion.toastHoldDuration)
        } catch {
            return
        }
        withAnimation(Motion.toastOut.animation(reduceMotion: self.reduceMotion)) {
            self.visibleMessage = nil
        }
        self.message = nil
    }
}

public extension View {

    /// 화면 아래(탭 바 12pt 위)에 토스트를 띄운다. `message`에 문구를 넣으면 나타나고, 사라지면 `nil`이 된다.
    func toast(message: Binding<String?>) -> some View {
        modifier(ToastPresenter(message: message))
    }
}

#Preview {
    @Previewable @State var message: String?
    VStack {
        Button("토스트 띄우기") { message = "살까말까를 올렸어요" }
            .buttonStyle(.ds(.primary))
        Toast("살까말까를 올렸어요")
    }
    .padding(Space.s20)
    .frame(maxHeight: .infinity)
    .toast(message: $message)
}
