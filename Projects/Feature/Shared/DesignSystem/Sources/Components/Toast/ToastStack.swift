import SwiftUI

public extension View {

    /// 붙인 뷰 하단에서 지정한 간격만큼 위에 토스트를 쌓는다. 기본 간격은 12pt다.
    /// 새 토스트는 맨 위에 붙고, 토스트마다 따로 사라지며, 사라진 자리는 위 토스트들이 내려와 메운다.
    /// 다 보여 준 토스트는 `items`에서 뺀다. 같은 목록은 한 곳에만 붙인다. 여러 화면에 붙이면 가려진 화면의 토스트가 멈춰 있다가 그 화면을 열 때 다시 보인다.
    ///
    /// ```swift
    /// @State private var toasts: [ToastItem] = []
    ///
    /// NavigationStack { LedgerHomeView() }
    ///     .toastStack(self.$toasts)
    /// ```
    func toastStack(_ items: Binding<[ToastItem]>, bottomSpacing: Space = .s12) -> some View {
        modifier(ToastStackModifier(items: items, bottomSpacing: bottomSpacing))
    }
}

// MARK: - ToastStackModifier

/// `toastStack(_:)`이 쓰는 모디파이어. 쌓는 순서와 빈자리 메우기를 맡는다.
struct ToastStackModifier: ViewModifier {

    /// 그릴 토스트 목록. 먼저 들어온 것이 앞에 있다.
    @Binding var items: [ToastItem]

    /// 기준 뷰의 하단과 가장 아래 토스트 사이의 간격이다.
    let bottomSpacing: Space

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                VStack(spacing: .s8) {
                    // 새 토스트가 위에 오도록 뒤집어 그린다.
                    ForEach(self.items.reversed()) { item in
                        ToastRow(item: item) {
                            self.remove(item)
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, .s20)
                .padding(.bottom, self.bottomSpacing)
                .allowsHitTesting(false)
            }
    }

    /// 다 사라진 토스트를 목록에서 빼고, 위 토스트들을 slide 모션으로 내린다.
    private func remove(_ item: ToastItem) {
        withAnimation(Motion.slide.animation(reduceMotion: self.reduceMotion)) {
            self.items.removeAll { $0.id == item.id }
        }
    }
}

// MARK: - ToastRow

/// 토스트 한 줄. 나타남 → 머묾 → 사라짐을 스스로 진행하고, 다 사라지면 `onFinish`를 부른다.
private struct ToastRow: View {

    /// 그릴 토스트.
    let item: ToastItem

    /// 다 사라졌을 때 할 일.
    let onFinish: () -> Void

    /// 지금 보이는지. 사라지는 중에도 자리는 차지한다.
    @State private var isVisible = false

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ToastView(message: self.item.message, kind: self.item.kind)
            .opacity(self.isVisible ? 1 : 0)
            .task(id: self.item.id) {
                await self.present()
            }
    }

    /// 나타남, 머묾, 사라짐을 차례로 진행한다.
    private func present() async {
        withAnimation(Motion.toastIn.animation(reduceMotion: self.reduceMotion)) {
            self.isVisible = true
        }
        AccessibilityNotification.Announcement(self.item.message).post()

        do {
            try await Task.sleep(for: Motion.toastInTotalDuration + Motion.toastHoldDuration)
            withAnimation(Motion.toastOut.animation(reduceMotion: self.reduceMotion)) {
                self.isVisible = false
            }
            try await Task.sleep(for: Motion.toastOutDuration)
        } catch {
            return
        }

        self.onFinish()
    }
}

#Preview {
    @Previewable @State var toasts: [ToastItem] = []
    @Previewable @State var count = 0

    Button("토스트 띄우기") {
        count += 1
        toasts.append(ToastItem(message: "\(count)번째 토스트", kind: count.isMultiple(of: 2) ? .failure : .success))
    }
    .buttonStyle(.ds(.primary, width: .hug))
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toastStack($toasts)
}
