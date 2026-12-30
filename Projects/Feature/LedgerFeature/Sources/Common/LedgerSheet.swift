import SwiftUI

import DesignSystem

// MARK: - LedgerSheet

/// 가계부 바텀시트의 공통 틀. 제목과 닫기 버튼 아래에 내용을 쌓고, 시트 높이를 내용에 맞춘다.
struct LedgerSheet<Content: View>: View {

    /// 왼쪽 위 제목.
    let title: String

    /// 제목 아래에 쌓을 내용.
    @ViewBuilder let content: Content

    /// 내용 높이. 시트 높이를 여기에 맞춘다.
    @State private var height: CGFloat = 0

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: .s24) {
            HStack {
                Text(self.title)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Spacer()

                IconButton(.close, touchSize: .small, accessibilityLabel: "닫기") {
                    self.dismiss()
                }
            }

            self.content
        }
        // 시트 높이가 정해지기 전의 좁은 높이에 맞춰 내용이 줄어들지 않게 한다.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            self.height = height
        }
        .presentationDetents([.height(self.height)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
    }
}
