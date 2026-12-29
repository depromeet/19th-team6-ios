import SwiftUI

// MARK: - DSSheetHeader

/// Figma `sheet_header`. 시트 맨 위의 제목과 닫기(×) 버튼. 제목 아래에 설명을 붙일 수 있다.
///
/// ```swift
/// DSSheetHeader(title: "어떻게 결정했나요?", message: "마감하면 멤버들에게 알려져요") { dismiss() }
/// ```
public struct DSSheetHeader: View {

    /// 제목.
    private let title: String

    /// 제목 아래 설명. 없으면 `nil`.
    private let message: String?

    /// 닫기(×)를 눌렀을 때 할 일.
    private let onClose: () -> Void

    /// 시트 머리를 만든다.
    public init(title: String, message: String? = nil, onClose: @escaping () -> Void) {
        self.title = title
        self.message = message
        self.onClose = onClose
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .s4) {
            HStack(spacing: .s8) {
                Text(self.title)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                IconButton(.close, touchSize: .small, accessibilityLabel: "닫기", action: self.onClose)
            }
            if let message = self.message {
                Text(message)
                    .typography(.body3)
                    .foregroundStyle(.textIconSecondary)
            }
        }
    }
}

// MARK: - DSFittedSheetModifier

/// 시트 높이를 내용 높이에 맞추고 흰 배경과 둥근 모서리를 입힌다. 내용이 남은 자리보다 크면 스크롤된다.
private struct DSFittedSheetModifier: ViewModifier {

    /// 위쪽 손잡이를 보일지.
    let showsDragIndicator: Bool

    /// 잰 내용 높이. 재기 전이면 0이고, 그동안은 화면 절반 높이로 띄운다.
    @State private var contentHeight: CGFloat = 0

    func body(content: Content) -> some View {
        ScrollView {
            content
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    self.contentHeight = height
                }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(self.contentHeight > 0 ? [.height(self.contentHeight)] : [.medium])
        .presentationBackground(Color.bgWt)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationDragIndicator(self.showsDragIndicator ? .visible : .hidden)
    }
}

// MARK: - dsFittedSheet

public extension View {

    /// `.sheet` 안쪽 내용에 붙여 시트 높이를 내용에 맞추고 흰 배경과 둥근 모서리를 입힌다.
    /// 키보드가 올라와 내용이 다 들어가지 않으면 스크롤된다.
    ///
    /// ```swift
    /// .sheet(isPresented: $isPresented) {
    ///     MenuContent().dsFittedSheet(showsDragIndicator: true)
    /// }
    /// ```
    func dsFittedSheet(showsDragIndicator: Bool = false) -> some View {
        self.modifier(DSFittedSheetModifier(showsDragIndicator: showsDragIndicator))
    }
}

#Preview {
    Color.bgPrimary
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            VStack(alignment: .leading, spacing: .s24) {
                DSSheetHeader(title: "시트 제목", message: "시트 설명", onClose: {})
                Button("확인") {}
                    .buttonStyle(.ds(.primary))
            }
            .padding(.horizontal, .s16)
            .padding(.top, .s24)
            .padding(.bottom, .s8)
            .dsFittedSheet()
        }
}
