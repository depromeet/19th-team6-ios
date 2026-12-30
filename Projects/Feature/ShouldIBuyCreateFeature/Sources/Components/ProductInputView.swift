import SwiftUI

import DesignSystem
import FeatureUtils

/// 사진 아래에서 상품명과 구매 금액, 주소를 입력한다.
struct ProductInputView: View {

    /// 다른 상품의 편집 상태와 섞이지 않는 입력값이다.
    @Bindable var product: ProductDraft
    let label: String?
    /// 선택한 상품의 링크를 편집할 때만 생성한다.
    let makeEditor: () -> ProductLinkViewModel
    /// 취소하면 임시 주소를 폐기한다.
    @State private var editor: ProductLinkViewModel?

    @State private var nameText = ""
    @State private var priceText = ""

    /// 금액 행 전체를 눌러 키패드를 연다.
    @FocusState private var editingPrice: Bool

    /// 입력하는 동안에도 금액을 세 자리씩 끊어 표시한다.
    var body: some View {
        VStack(alignment: .leading, spacing: .s16) {
            PhotoPickerView(
                photos: self.product.photos,
                onAdd: self.product.addPhotos,
                onRemove: self.product.removePhoto,
                isLoading: self.$product.isLoadingPhotos,
                label: self.label
            )
            TextField("", text: self.$nameText)
                .onChange(of: self.product.name, initial: true) { _, value in
                    self.nameText = value
                }
                .onChange(of: self.nameText) { _, value in
                    self.product.updateName(value)
                    if self.product.name != value { self.nameText = self.product.name }
                }
                .typography(.body3, weight: .medium)
                .accessibilityLabel("상품명 (선택)")
                .background(alignment: .leading) {
                    if self.product.name.isEmpty {
                        self.placeholder("상품명을 입력해주세요", scale: .body3).allowsHitTesting(false)
                    }
                }
                .padding(.bottom, .s12).overlay(alignment: .bottom) { Color.borderSubtle.frame(height: 1) }
            HStack(spacing: 0) {
                TextField(
                    "0",
                    text: self.$priceText,
                    prompt: Text("0").foregroundColor(.textIconTertiary)
                )
                .onChange(of: self.product.price, initial: true) { _, price in
                    self.priceText = price.map(AmountFormat.number) ?? ""
                }
                .onChange(of: self.priceText) { _, value in
                    self.product.updatePrice(value)
                    let formatted = self.product.price.map(AmountFormat.number) ?? ""
                    if formatted != value { self.priceText = formatted }
                }
                .focused(self.$editingPrice).keyboardType(.numberPad).fixedSize(horizontal: true, vertical: false)
                Text("원").foregroundStyle(self.product.price == nil ? Color.textIconTertiary : .textIconPrimaryBk)
                Spacer()
            }.contentShape(Rectangle()).onTapGesture { self.editingPrice = true }.typography(.body2, weight: .medium)
                .padding(.bottom, .s12).overlay(alignment: .bottom) { Color.borderSubtle.frame(height: 1) }
            Button { self.editor = self.makeEditor() } label: {
                HStack(spacing: .s8) {
                    IconView(.link, size: .s20).foregroundStyle(.textIconTertiary)
                    if let url = self.product.url {
                        Text(url.voteDisplayAddress).typography(.caption1, weight: .medium)
                            .lineLimit(1).truncationMode(.middle)
                    } else {
                        self.placeholder("링크를 넣어주세요", scale: .caption1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, .s12).contentShape(Rectangle())
            }.buttonStyle(.plain).overlay(alignment: .bottom) { Color.borderSubtle.frame(height: 1) }
        }.padding(.horizontal, .s20).padding(.vertical, .s12)
            .sheet(item: self.$editor) { editor in
                ProductLinkSheet(viewModel: editor) { self.product.link = $0 }
                    .presentationBackground(Color.bgWt)
            }
    }

    /// 선택 표시는 입력 안내보다 가볍게 표시한다.
    private func placeholder(_ title: String, scale: TypeScale) -> some View {
        HStack(spacing: .s4) {
            Text(title).typography(scale, weight: .medium)
            Text("(선택)").typography(.caption1)
        }.foregroundStyle(.textIconTertiary)
    }
}
