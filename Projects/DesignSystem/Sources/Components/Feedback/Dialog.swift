import SwiftUI

// MARK: - Dialog

/// Figma `dialog`. 제목, 설명, 취소·확인 버튼이 있는 확인 창. 화면에 띄울 때는 `.dsDialog`를 쓴다.
public struct Dialog: View {

    /// 제목.
    private let title: String

    /// 설명. 없으면 `nil`.
    private let message: String?

    /// 확인 버튼 글자.
    private let confirmTitle: String

    /// 취소 버튼 글자.
    private let cancelTitle: String

    /// 확인을 눌렀을 때 할 일.
    private let onConfirm: () -> Void

    /// 취소를 눌렀을 때 할 일.
    private let onCancel: () -> Void

    /// 확인 창을 만든다.
    public init(
        title: String,
        message: String? = nil,
        confirmTitle: String,
        cancelTitle: String = "취소",
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.cancelTitle = cancelTitle
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: Space.s16) {
            VStack(alignment: .leading, spacing: Space.s4) {
                Text(self.title)
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                if let message {
                    Text(message)
                        .typography(.body3, weight: .regular)
                        .foregroundStyle(.textIconSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: Space.s8) {
                Button(self.cancelTitle, action: self.onCancel)
                    .buttonStyle(.ds(.secondary))
                Button(self.confirmTitle, action: self.onConfirm)
                    .buttonStyle(.ds(.primary))
            }
        }
        .padding(.top, Space.s24)
        .padding(.horizontal, Space.s20)
        .padding(.bottom, Space.s20)
        .background(.bgWt, in: .rect(cornerRadius: Radius.r24))
        .accessibilityAddTraits(.isModal)
    }
}

// MARK: - DialogPresenter

/// `.dsDialog`가 쓰는 모디파이어. 내비게이션 바와 탭 바까지 화면 전체를 어둡게 덮고 가운데에 확인 창을 띄운다.
/// Figma에 다이얼로그 모션이 없어서 시트가 올라오는 기본 애니메이션을 끄고 바로 띄운다.
struct DialogPresenter: ViewModifier {

    /// 어두운 덮개 색. Figma에 값이 없어 검정 40%로 정했다(디자이너 확인 필요).
    private static let dimColor = Color.black.opacity(0.4)

    /// 띄울지 여부.
    @Binding var isPresented: Bool

    /// 띄울 확인 창.
    let dialog: Dialog

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: self.$isPresented) {
                ZStack {
                    Self.dimColor
                        .ignoresSafeArea()
                    self.dialog
                        .padding(.horizontal, Space.s32)
                }
                .presentationBackground(.clear)
            }
            .transaction(value: self.isPresented) { transaction in
                transaction.disablesAnimations = true
            }
    }
}

public extension View {

    /// 확인 창을 띄운다. 버튼을 누르면 할 일을 실행하고 창을 닫는다.
    func dsDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String? = nil,
        confirmTitle: String,
        cancelTitle: String = "취소",
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        let dialog = Dialog(
            title: title,
            message: message,
            confirmTitle: confirmTitle,
            cancelTitle: cancelTitle,
            onConfirm: {
                isPresented.wrappedValue = false
                onConfirm()
            },
            onCancel: {
                isPresented.wrappedValue = false
                onCancel()
            }
        )
        return modifier(DialogPresenter(isPresented: isPresented, dialog: dialog))
    }
}

#Preview {
    Dialog(
        title: "기록을 삭제할까요?",
        message: "삭제한 기록은 되돌릴 수 없어요.",
        confirmTitle: "삭제",
        onConfirm: {},
        onCancel: {}
    )
    .padding(Space.s32)
    .frame(maxHeight: .infinity)
    .background(.black.opacity(0.4))
}
