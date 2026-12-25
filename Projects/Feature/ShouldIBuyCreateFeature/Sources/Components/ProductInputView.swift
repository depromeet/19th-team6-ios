import SwiftUI

import DesignSystem
import FeatureUtils

/// 사진 아래에서 상품명과 구매 금액, 주소를 입력한다.
struct ProductInputView: View {

    /// 사진 행에 표시할 상품이다.
    let product: ProductDraft
    /// 금액을 숫자로 변환할 때 호출한다.
    let onPrice: (String) -> Void
    /// 가격 위에 표시하는 선택 입력값이다.
    @Binding var name: String
    /// 주소 편집 시트를 연다.
    let onLink: () -> Void
    /// 사진 선택과 삭제를 담당한다.
    let picker: PhotoPickerView

    /// 금액 행 전체를 눌러 키패드를 연다.
    @FocusState private var editingPrice: Bool

    /// 입력하는 동안에도 금액을 세 자리씩 끊어 표시한다.
    var body: some View {
        VStack(alignment: .leading, spacing: .s16) {
            self.picker
            TextField("", text: self.$name)
                .typography(.body3, weight: .medium)
                .accessibilityLabel("상품명 (선택)")
                .background(alignment: .leading) {
                    if self.name.isEmpty {
                        self.placeholder("상품명을 입력해주세요", scale: .body3).allowsHitTesting(false)
                    }
                }
                .padding(.bottom, .s12).overlay(alignment: .bottom) { Color.borderSubtle.frame(height: 1) }
            HStack(spacing: 0) {
                TextField(
                    "0",
                    text: Binding(
                        get: { self.product.price.map(AmountFormat.number) ?? "" },
                        set: { self.onPrice($0) }
                    ),
                    prompt: Text("0").foregroundColor(.textIconTertiary)
                )
                .focused(self.$editingPrice).keyboardType(.numberPad).fixedSize(horizontal: true, vertical: false)
                Text("원").foregroundStyle(self.product.price == nil ? Color.textIconTertiary : .textIconPrimaryBk)
                Spacer()
            }.contentShape(Rectangle()).onTapGesture { self.editingPrice = true }.typography(.body2, weight: .medium)
                .padding(.bottom, .s12).overlay(alignment: .bottom) { Color.borderSubtle.frame(height: 1) }
            Button(action: self.onLink) {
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
    }

    /// 선택 표시는 입력 안내보다 가볍게 표시한다.
    private func placeholder(_ title: String, scale: TypeScale) -> some View {
        HStack(spacing: .s4) {
            Text(title).typography(scale, weight: .medium)
            Text("(선택)").typography(.caption1)
        }.foregroundStyle(.textIconTertiary)
    }
}
