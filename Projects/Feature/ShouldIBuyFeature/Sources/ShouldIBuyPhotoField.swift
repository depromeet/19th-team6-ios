import Foundation
import ImageIO
import PhotosUI
import SwiftUI
import UIKit

import ShouldIBuyDomain

// MARK: - ShouldIBuyPhotoField

/// 선택한 상품 사진을 표시하고 변경합니다.
@MainActor
struct ShouldIBuyPhotoField {

    /// 사진이 바뀌면 갱신할 상품입니다.
    @Binding var item: ShouldIBuy.Item

    /// 비교 항목에 붙는 A 또는 B 표시입니다.
    let label: String?

    /// 사진 영역의 높이입니다.
    let height: CGFloat

    /// 사진을 불러오는 동안 등록 상태를 갱신합니다.
    let onLoading: (Bool) -> Void

    /// 선택한 사진을 확대합니다.
    let onPreview: (UIImage) -> Void

    /// 사진을 불러오는 데 실패했음을 알립니다.
    let onFailure: () -> Void

    /// 사진 보관함에서 고른 항목입니다.
    @State private var selection: PhotosPickerItem?

    /// 현재 항목의 사진을 읽고 있는지 나타냅니다.
    @State private var isLoading = false

    /// 상품과 선택 결과를 연결합니다.
    init(
        item: Binding<ShouldIBuy.Item>,
        label: String?,
        height: CGFloat,
        onLoading: @escaping (Bool) -> Void,
        onPreview: @escaping (UIImage) -> Void,
        onFailure: @escaping () -> Void
    ) {
        self._item = item
        self.label = label
        self.height = height
        self.onLoading = onLoading
        self.onPreview = onPreview
        self.onFailure = onFailure
    }
}

// MARK: - View

extension ShouldIBuyPhotoField: View {

    /// 사진 첨부 버튼 또는 고른 사진과 제거 버튼입니다.
    var body: some View {
        Color(uiColor: .secondarySystemBackground)
            .frame(height: self.height)
            .overlay {
                if self.isLoading {
                    ProgressView()
                } else if let data = self.item.photo, let image = UIImage(data: data) {
                    Button {
                        self.onPreview(image)
                    } label: {
                        GeometryReader { geometry in
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("상품 사진 크게 보기")
                } else {
                    PhotosPicker(selection: self.$selection, matching: .images) {
                        Image("ShouldIBuyCamera")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("상품 사진 추가")
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(alignment: .topLeading) {
                if let label = self.label {
                    Text(label)
                        .font(.caption.weight(.bold))
                        .padding(7)
                        .foregroundStyle(Color(uiColor: .systemBackground))
                        .background(Color.primary, in: Circle())
                        .padding(8)
                        .allowsHitTesting(false)
                }
            }
            .overlay(alignment: .topTrailing) {
                if self.item.photo != nil && !self.isLoading {
                    Button(action: self.removePhotoButtonDidTap) {
                        Image("ShouldIBuyRemovePhoto")
                            .frame(minWidth: 44, minHeight: 44, alignment: .topTrailing)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("상품 사진 제거")
                }
            }
            .task(id: self.selection) {
                guard let selection = self.selection else { return }
                await self.loadPhoto(selection)
            }
    }

    /// 사진을 제거하고 같은 사진을 다시 선택할 수 있게 합니다.
    private func removePhotoButtonDidTap() {
        self.selection = nil
        self.item.photo = nil
    }

    /// 고른 사진을 저장용 크기로 읽습니다.
    private func loadPhoto(_ selection: PhotosPickerItem) async {
        self.isLoading = true
        self.onLoading(true)
        defer {
            self.isLoading = false
            self.onLoading(false)
        }
        do {
            guard let data = try await selection.loadTransferable(type: Data.self) else {
                self.onFailure()
                return
            }
            try Task.checkCancellation()
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                      kCGImageSourceCreateThumbnailFromImageAlways: true,
                      kCGImageSourceCreateThumbnailWithTransform: true,
                      kCGImageSourceThumbnailMaxPixelSize: 1600
                  ] as CFDictionary),
                  let photo = UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.86)
            else {
                self.onFailure()
                return
            }
            self.item.photo = photo
        } catch is CancellationError {
            return
        } catch {
            self.onFailure()
        }
    }
}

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
