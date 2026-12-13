import SwiftUI

public extension View {

    /// 붙인 뷰 바닥(안전 영역에서 12pt 위)에 토스트를 쌓아 그린다.
    /// 새 토스트는 맨 위에 붙고, 토스트마다 따로 사라지며, 사라진 자리는 위 토스트들이 내려와 메운다.
    /// 다 보여 준 토스트는 `items`에서 뺀다. 목록은 앱 전체에서 하나만 두고 여러 화면에 같은 Binding을 넘긴다.
    ///
    /// ```swift
    /// @State private var toasts: [ToastItem] = []
    ///
    /// LedgerHomeView()
    ///     .toastStack(self.$toasts)
    /// ```
    func toastStack(_ items: Binding<[ToastItem]>) -> some View {
        modifier(ToastStackModifier(items: items))
    }
}

// MARK: - ToastStackModifier

/// `toastStack(_:)`이 쓰는 모디파이어. 쌓는 순서와 빈자리 메우기를 맡는다.
struct ToastStackModifier: ViewModifier {

    /// 앱 전체 토스트 목록. 먼저 들어온 것이 앞에 있다.
    @Binding var items: [ToastItem]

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
                .padding(.horizontal, .s20)
                .padding(.bottom, .s12)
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
    @State private var isVisible: Bool

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 다른 탭에서 이미 다 나타난 토스트면 처음부터 보이게 그린다.
    init(item: ToastItem, onFinish: @escaping () -> Void) {
        self.item = item
        self.onFinish = onFinish
        self._isVisible = State(initialValue: Self.elapsed(since: item.createdAt) >= Motion.toastInTotalDuration)
    }

    var body: some View {
        ToastView(message: self.item.message)
            .opacity(self.isVisible ? 1 : 0)
            .task(id: self.item.id) {
                await self.present()
            }
    }

    /// 토스트가 들어온 시각을 기준으로 남은 단계만 진행한다. 다른 탭에서 이미 보인 토스트는 등장 없이 남은 시간만 머문다.
    private func present() async {
        let elapsed = Self.elapsed(since: self.item.createdAt)

        if !self.isVisible {
            withAnimation(Motion.toastIn.animation(reduceMotion: self.reduceMotion)) {
                self.isVisible = true
            }
            AccessibilityNotification.Announcement(self.item.message).post()
        }

        do {
            try await Task.sleep(for: max(.zero, Motion.toastInTotalDuration + Motion.toastHoldDuration - elapsed))
            withAnimation(Motion.toastOut.animation(reduceMotion: self.reduceMotion)) {
                self.isVisible = false
            }
            try await Task.sleep(for: Motion.toastOutDuration)
        } catch {
            return
        }

        self.onFinish()
    }

    /// 토스트가 목록에 들어온 뒤 지난 시간.
    private static func elapsed(since date: Date) -> Duration {
        .seconds(Date.now.timeIntervalSince(date))
    }
}

#Preview {
    @Previewable @State var toasts: [ToastItem] = []
    @Previewable @State var count = 0

    Button("토스트 띄우기") {
        count += 1
        toasts.append(ToastItem(message: "\(count)번째 토스트"))
    }
    .buttonStyle(.ds(.primary, width: .hug))
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .toastStack($toasts)
}
