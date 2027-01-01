import SwiftUI

// MARK: - ToastView

/// Figma `toast`. 체크 아이콘과 문구가 든 글래스 캡슐. 띄울 때는 `toastStack(_:)`이 그린다.
struct ToastView: View {

    /// 보여 줄 문구.
    let message: String

    var body: some View {
        HStack(spacing: .s6) {
            IconView(.checkCircleFill, size: .s24)
                .foregroundStyle(.brand600)
            Text(self.message)
                .typography(.body3, weight: .medium)
                .multilineTextAlignment(.leading)
        }
        .foregroundStyle(.textIconPrimaryBk)
        .padding(.leading, .s16)
        .padding(.trailing, .s20)
        .padding(.vertical, .s12)
        .dsGlass(in: .capsule, isClear: false, tint: .white.opacity(Layout.tintOpacity))
        .shadow(color: .black.opacity(Layout.shadowOpacity), radius: Layout.shadowRadius, y: Layout.shadowY)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Layout

/// Figma `toast`의 배경과 그림자 값.
private enum Layout {

    static let tintOpacity: Double = 0.2

    static let shadowOpacity: Double = 0.12
    static let shadowRadius: CGFloat = 12
    static let shadowY: CGFloat = 2
}

#Preview {
    VStack(spacing: .s8) {
        ToastView(message: "내역을 기록했어요")
        ToastView(message: "2개 내역을 채팅방에 공유했어요")
    }
    .padding(.s20)
}
