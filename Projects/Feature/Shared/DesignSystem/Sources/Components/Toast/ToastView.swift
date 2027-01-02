import SwiftUI

// MARK: - ToastView

/// Figma `toast`(state=success, fail). 결과 아이콘과 문구가 든 글래스 캡슐. 띄울 때는 `toastStack(_:)`이 그린다.
struct ToastView: View {

    /// 보여 줄 문구.
    let message: String

    /// 아이콘을 정하는 토스트 종류.
    let kind: ToastKind

    var body: some View {
        HStack(spacing: .s6) {
            self.icon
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

    /// 종류에 맞는 아이콘.
    private var icon: some View {
        switch self.kind {
        case .success:
            IconView(.checkCircleFill, size: .s24)
                .foregroundStyle(.brand600)
        case .failure:
            IconView(.closeCircleFill, size: .s24)
                .foregroundStyle(Primitive.statusRed600)
        }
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
        ToastView(message: "내역을 기록했어요", kind: .success)
        ToastView(message: "잠시 후 다시 시도해 주세요", kind: .failure)
    }
    .padding(.s20)
}
