import Foundation
import SwiftUI

import ShouldIBuyDomain

// MARK: - ShouldIBuyProductLinkSheet

/// 상품 링크를 추가하거나 수정하는 시트입니다.
@MainActor
struct ShouldIBuyProductLinkSheet {

    /// 선택을 완료하면 갱신할 링크입니다.
    @Binding private var productURL: URL?

    /// 입력 중인 링크입니다.
    @State private var productURLString: String

    /// 링크 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 기존 링크로 편집을 시작합니다.
    init(productURL: Binding<URL?>) {
        self._productURL = productURL
        self._productURLString = State(initialValue: productURL.wrappedValue?.absoluteString ?? "")
    }
}

// MARK: - View

extension ShouldIBuyProductLinkSheet: View {

    /// 상품 링크의 입력 영역입니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "링크 추가", actionTitle: "추가하기", isActionDisabled: self.validatedProductURL == nil) {
            self.productURL = self.validatedProductURL
            self.dismiss()
        } content: {
            TextField("상품 링크를 붙여넣어주세요", text: self.$productURLString, axis: .vertical)
                .keyboardType(.URL)
                .textContentType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            if self.productURL != nil {
                Button("링크 삭제", role: .destructive) {
                    self.productURL = nil
                    self.dismiss()
                }
            }
        }
        .presentationDetents([.height(290), .large])
    }

    /// 실제로 열 수 있는 HTTP 및 HTTPS 링크만 받습니다.
    private var validatedProductURL: URL? {
        let input = self.productURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = input.contains("://") ? input : "https://\(input)"
        guard !input.isEmpty,
              !input.contains(where: \.isWhitespace),
              let url = URL(string: normalized),
              ShouldIBuyProduct.isSupportedProductURL(url)
        else { return nil }
        return url
    }
}
