import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ProductLinkSheet

/// 추가하기를 누를 때까지 기존 링크를 유지한다.
struct ProductLinkSheet: View {

    /// 편집 중인 주소다.
    let viewModel: ProductLinkViewModel
    /// 확정된 주소를 전달한다.
    let confirm: (String) -> Void
    /// 취소하면 편집값을 폐기한다.
    @Environment(\.dismiss) private var dismiss
    /// 키보드를 유지한 채 완료 상태에서는 기본 테두리로 표시한다.
    @State private var focused = false

    /// 입력 중에만 초록 테두리와 커서를 표시한다.
    private var editing: Bool { self.focused && self.viewModel.current == nil }

    /// 미리보기 유무에 따라 시트 높이를 바꾼다.
    var body: some View {
        VStack(spacing: .s24) {
            SheetHeader(title: "링크 추가") { self.dismiss() }
            VStack(spacing: .s12) {
                LinkAddressField(value: self.viewModel.value, completed: self.viewModel.current != nil,
                                 focused: self.$focused, update: self.viewModel.update,
                                 submit: self.viewModel.submitAddress)
                    .inputFieldStyle(isFocused: self.editing, showsClearButton: !self.viewModel.value.isEmpty) {
                        self.focused = true
                    } onClear: {
                        self.viewModel.update("")
                    }
                if let current = self.viewModel.current { self.card(current) }
            }
            Button(self.viewModel.removing ? "삭제하기" : "추가하기") {
                guard let result = self.viewModel.result else {
                    return
                }
                self.confirm(result)
                self.dismiss()
            }.buttonStyle(.ds(.primary)).disabled(self.viewModel.result == nil)
        }
        .padding(.horizontal, .s16).padding(.top, .s24).padding(.bottom, .s16)
        .presentationDetents([.height(self.viewModel.current == nil ? Layout.compact : Layout.expanded)])
        .presentationDragIndicator(.hidden)
        .foregroundStyle(.textIconPrimaryBk).tint(.brand500)
        .task(id: self.viewModel.revision) { await self.viewModel.loadPreview() }
    }

    /// 제목과 이미지가 없는 사이트는 주소와 기본 아이콘을 표시한다.
    private func card(_ preview: ProductPreview) -> some View {
        Link(destination: preview.url) {
            HStack(spacing: .s12) {
                Thumbnail(data: preview.image)
                VStack(alignment: .leading, spacing: .s4) {
                    Text(preview.title ?? preview.url.host() ?? "").typography(.body3, weight: .medium)
                    Text(preview.url.voteDisplayAddress).typography(.caption1).foregroundStyle(.textIconTertiary)
                }.lineLimit(1)
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right.square").font(.system(size: Space.s16.rawValue))
                    .frame(width: Space.s20.rawValue, height: Space.s20.rawValue)
                    .foregroundStyle(.textIconTertiary).accessibilityHidden(true)
            }.padding(.s12).frame(height: Layout.card)
                .background(.bgPrimary, in: RoundedRectangle(cornerRadius: Radius.r12))
        }.buttonStyle(.plain)
    }
}

// MARK: - Thumbnail

/// 썸네일이 없으면 링크 아이콘으로 표시한다.
private struct Thumbnail: View {

    /// 페이지가 제공한 이미지 바이트다.
    let data: Data?

    /// 정사각형 안에 원본 비율로 표시한다.
    var body: some View {
        Color.bgWt.overlay {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFit()
            } else {
                IconView(.link, size: .s20).foregroundStyle(.textIconTertiary)
            }
        }.frame(width: Layout.thumbnail, height: Layout.thumbnail)
            .clipShape(RoundedRectangle(cornerRadius: Radius.r8))
    }
}

extension URL {

    /// 화면에서는 https://example.com을 example.com으로 줄여 보여 준다.
    var voteDisplayAddress: String {
        self.absoluteString.components(separatedBy: "://").dropFirst().joined(separator: "://")
    }
}

// MARK: - LinkAddressField

/// Return을 주소 확인에 사용하면서 키보드를 닫지 않는 한 줄 입력창이다.
private struct LinkAddressField: UIViewRepresentable {

    /// 시트에서 편집 중인 주소다.
    let value: String
    /// 미리보기가 준비된 동안 커서를 숨긴다.
    let completed: Bool
    /// 키보드를 받았는지. 키보드가 열리고 닫히면 바뀌고, 시트가 `true`로 바꾸면 키보드를 연다.
    @Binding var focused: Bool
    /// 입력값을 작성 상태에 반영한다.
    let update: (String) -> Void
    /// Return으로 미리보기를 요청한다.
    let submit: () -> Void

    /// 포커스와 입력 이벤트를 중계한다.
    func makeCoordinator() -> Coordinator { Coordinator(field: self) }

    /// 붙여넣은 URL의 대소문자와 기호를 유지한다.
    func makeUIView(context: Context) -> UITextField {
        let input = AddressInput()
        input.placeholder = "링크를 넣어주세요"
        input.accessibilityLabel = "상품 링크"
        input.keyboardType = .URL
        input.returnKeyType = .go
        input.autocapitalizationType = .none
        input.autocorrectionType = .no
        input.smartQuotesType = .no
        input.smartDashesType = .no
        input.textColor = UIColor(Color.textIconPrimaryBk)
        input.font = UIFont(name: "Pretendard-Medium", size: Layout.fontSize) ?? .systemFont(
            ofSize: Layout.fontSize,
            weight: .medium
        )
        input.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        input.delegate = context.coordinator
        input.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        return input
    }

    /// 편집 중인 커서 위치와 한글 조합을 보존한다.
    func updateUIView(_ input: UITextField, context: Context) {
        context.coordinator.field = self
        if input.markedTextRange == nil && input.text != self.value { input.text = self.value }
        input.tintColor = self.completed ? .clear : UIColor(Color.brand500)
        if self.focused && !input.isFirstResponder {
            Task { @MainActor in input.becomeFirstResponder() }
        }
    }

    /// 시트가 창에 붙을 때 한 번만 키보드를 연다.
    final class AddressInput: UITextField {

        /// 시트 높이 변경으로 키보드를 다시 열지 않는다.
        private var opened = false

        /// 표시되기 전에는 포커스를 요청하지 않는다.
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard self.window != nil, !self.opened else {
                return
            }
            self.opened = true
            Task { @MainActor [weak self] in self?.becomeFirstResponder() }
        }
    }

    /// UIKit 이벤트를 시트에 전달한다.
    final class Coordinator: NSObject, UITextFieldDelegate {

        /// 최신 입력 상태와 콜백이다.
        var field: LinkAddressField

        /// 입력창을 연결한다.
        init(field: LinkAddressField) { self.field = field }

        /// 붙여넣기와 삭제도 같은 경로로 전달한다.
        @objc func changed(_ input: UITextField) { self.field.update(input.text ?? "") }

        /// 키보드가 열리면 입력 테두리를 표시한다.
        func textFieldDidBeginEditing(_ textField: UITextField) { self.field.focused = true }

        /// 다른 입력창으로 이동하면 강조를 해제한다.
        func textFieldDidEndEditing(_ textField: UITextField) { self.field.focused = false }

        /// 실제 첨부는 추가하기에서만 확정한다.
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            self.field.submit()
            return false
        }
    }
}

// MARK: - Layout

/// 키보드 위에 표시되는 링크 시트의 크기다.
private enum Layout {

    static let fontSize: CGFloat = 16
    static let thumbnail: CGFloat = 48
    static let card: CGFloat = 72
    static let compact: CGFloat = 232
    static let expanded: CGFloat = compact + Space.s12.rawValue + card
}
