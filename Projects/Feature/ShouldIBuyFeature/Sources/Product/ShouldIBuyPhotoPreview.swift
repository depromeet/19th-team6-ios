import SwiftUI
import UIKit

// MARK: - ShouldIBuyPhotoPreview

/// 첨부 사진을 확대하고 비교 사진 사이를 이동합니다.
@MainActor
struct ShouldIBuyPhotoPreview {

    /// 확대할 사진과 비교 항목 이름입니다.
    let photos: [(label: String?, image: UIImage)]

    /// 확대를 닫습니다.
    let onClose: () -> Void

    /// 현재 보고 있는 사진의 위치입니다.
    @State private var selection: Int

    /// 고른 사진부터 확대를 시작합니다.
    init(photos: [(label: String?, image: UIImage)], initialIndex: Int, onClose: @escaping () -> Void) {
        self.photos = photos
        self.onClose = onClose
        self._selection = State(initialValue: initialIndex)
    }
}

// MARK: - View

extension ShouldIBuyPhotoPreview: View {

    /// 전체 화면 사진과 비교 사진 전환을 제공합니다.
    var body: some View {
        NavigationStack {
            TabView(selection: self.$selection) {
                ForEach(self.photos.indices, id: \.self) { index in
                    let photo = self.photos[index]
                    Image(uiImage: photo.image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel(photo.label.map { "상품 \($0) 사진" } ?? "상품 사진")
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: self.photos.count > 1 ? .always : .never))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: self.onClose) {
                        Image("ShouldIBuyClose")
                    }
                    .accessibilityLabel("닫기")
                }
            }
        }
    }
}
