import SwiftUI

// MARK: - ToastView

/// Figma `toast`. 체크 아이콘과 문구가 든 글래스 캡슐. 띄울 때는 `toastStack(_:)`이 그린다.
struct ToastView: View {

    /// Figma `glass_fill` 색 rgba(14, 81, 80, 0.8). Figma 변수가 없어 이 컴포넌트 안에만 둔다.
    private static let tint = Color(red: 14 / 255, green: 81 / 255, blue: 80 / 255).opacity(0.8)

    /// 보여 줄 문구.
    let message: String

    var body: some View {
        HStack(spacing: .s8) {
            IconView(.checkCircleFill, size: .s20)
            Text(self.message)
                .typography(.body3, weight: .medium)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(.textIconPrimaryWt)
        .padding(.leading, .s16)
        .padding(.trailing, .s20)
        .padding(.vertical, .s12)
        .dsGlass(in: .capsule, tint: Self.tint, fallbackBackground: Self.tint)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: .s8) {
        ToastView(message: "내역을 기록했어요")
        ToastView(message: "2개 내역을 채팅방에 공유했어요")
    }
    .padding(.s20)
}
