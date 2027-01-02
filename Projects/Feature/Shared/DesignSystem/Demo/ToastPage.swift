import SwiftUI

import DesignSystem

// MARK: - ToastPage

/// toast. 앱처럼 목록을 이 화면이 들고, 버튼은 `showToast`로만 띄운다.
struct ToastPage: View {

    /// 이 화면의 토스트 목록. 앱에서는 App이 들고 있는 자리.
    @State private var toasts: [ToastItem] = []

    var body: some View {
        DemoPage {
            ToastButtons()
        }
        .toastStack(self.$toasts)
        .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] item in
            toasts.wrappedValue.append(item)
        })
    }
}

// MARK: - ToastButtons

/// 토스트를 띄우는 버튼들. Feature 화면처럼 Environment의 `showToast`만 쓴다.
private struct ToastButtons: View {

    /// 돌아가며 띄울 문구. Figma 화면에 나오는 토스트 문구들.
    private static let messages = [
        "내역을 기록했어요",
        "2개 내역을 채팅방에 공유했어요",
        "살까말까를 올렸어요",
        "12월도 450,000원으로 시작해요",
        "환불을 반영했어요"
    ]

    /// 토스트를 띄우는 함수.
    @Environment(\.showToast) private var showToast

    /// 다음에 띄울 문구 순번.
    @State private var nextIndex = 0

    var body: some View {
        DemoSection(title: "띄우기") {
            Button("성공 토스트") {
                self.showNext()
            }
            .buttonStyle(.ds(.primary))

            Button("실패 토스트") {
                self.showToast("잠시 후 다시 시도해 주세요", kind: .failure)
            }
            .buttonStyle(.ds(.danger))

            Button("0.6초 간격으로 3개") {
                Task {
                    for _ in 0 ..< 3 {
                        self.showNext()
                        try? await Task.sleep(for: .milliseconds(600))
                    }
                }
            }
            .buttonStyle(.ds(.secondary))

            Button("긴 문구") {
                self.showToast("12월 목표를 400,000원으로 바꿨어요. 변경한 목표는 12월 모든 날짜에 적용돼요")
            }
            .buttonStyle(.ds(.secondary))
        }
    }

    /// 다음 문구로 토스트를 띄운다.
    private func showNext() {
        self.showToast(Self.messages[self.nextIndex % Self.messages.count])
        self.nextIndex += 1
    }
}

#Preview("ToastPage") {
    NavigationStack {
        ToastPage()
    }
}
