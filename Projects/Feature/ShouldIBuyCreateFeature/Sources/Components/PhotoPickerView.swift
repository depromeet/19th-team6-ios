import PhotosUI
import SwiftUI

import DesignSystem

// MARK: - PhotoPickerView

/// 남은 자리에 사진을 추가하고 첨부한 사진을 제거한다.
struct PhotoPickerView: View {

    /// 선택 순서대로 표시한다.
    let photos: [Data]
    /// 변환을 마친 사진을 한 번에 넘긴다.
    let onAdd: ([Data]) -> Void
    /// 지울 사진의 위치를 넘긴다.
    let onRemove: (Int) -> Void
    /// 사진을 가져오는 동안 등록을 막는다.
    @Binding var isLoading: Bool
    let label: String?
    /// 사진첩에서 방금 고른 항목이다.
    @State private var selection: [PhotosPickerItem] = []
    /// 일부 사진을 읽지 못하면 안내한다.
    @State private var failed = false

    /// 누른 사진부터 전체 화면으로 보여 준다.
    @State private var preview: PhotoPage?

    /// 사진첩 표시 여부다.
    @State private var picking = false

    /// 남은 개수만큼만 선택할 수 있다.
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: .s8) {
                Button { self.picking = true } label: {
                    VStack(spacing: .s2) {
                        if self.isLoading { ProgressView() }
                        else { IconView(.cameraFill, size: .s24) }
                        HStack(spacing: 0) {
                            Text("\(self.photos.count)")
                                .foregroundStyle(self.photos.isEmpty ? Color.textIconTertiary : .red)
                            Text("/\(VoteCreatePolicy.photoLimit)")
                        }.typography(.caption2, weight: .medium)
                    }
                    .foregroundStyle(.textIconTertiary)
                    .frame(width: Layout.side, height: Layout.side)
                    .background(.bgSecondary, in: RoundedRectangle(cornerRadius: .r12))
                }
                .photosPicker(
                    isPresented: self.$picking,
                    selection: self.$selection,
                    maxSelectionCount: max(1, VoteCreatePolicy.photoLimit - self.photos.count),
                    selectionBehavior: .ordered,
                    matching: .images
                )
                .accessibilityLabel("사진 추가")
                .disabled(self.photos.count >= VoteCreatePolicy.photoLimit)
                ForEach(self.photos.indices, id: \.self) { index in
                    if let image = UIImage(data: self.photos[index]) {
                        Button {
                            self.preview = PhotoPage(index: index)
                        } label: {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(width: Layout.side, height: Layout.side)
                                .clipShape(RoundedRectangle(cornerRadius: .r12))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(index + 1)번째 사진 크게 보기")
                        .overlay(alignment: .topTrailing) {
                            Button { self.onRemove(index) } label: {
                                IconView(.close, size: .s12).foregroundStyle(.bgWt)
                                    .frame(width: Layout.badge, height: Layout.badge)
                                    .background(.textIconPrimaryBk, in: Circle())
                            }
                            .accessibilityLabel("\(index + 1)번째 사진 삭제")
                            .offset(x: Space.s4.rawValue, y: -Space.s4.rawValue)
                        }
                    }
                }
            }.padding(.vertical, .s4).padding(.trailing, .s4)
        }
        .scrollIndicators(.hidden)
        .disabled(self.isLoading)
        .fullScreenCover(item: self.$preview) { page in
            AttachmentViewer(photos: self.photos, label: self.label, index: page.index)
        }
        .task(id: self.selection) {
            guard !self.selection.isEmpty else {
                return
            }
            self.isLoading = true
            defer { self.isLoading = false }
            var result: [Data] = []
            for item in self.selection {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let photo = await Self.resize(data) { result.append(photo) }
            }
            guard !Task.isCancelled else {
                return
            }
            self.failed = result.count != self.selection.count
            self.onAdd(result)
            self.selection = []
        }
        .alert("일부 사진을 불러오지 못했어요", isPresented: self.$failed) { Button("확인") {} }
    }

    /// 원본을 전부 디코딩하지 않고 회전 방향을 반영한 축소본을 만든다.
    private nonisolated static func resize(_ data: Data) async -> Data? {
        await Task.detached(priority: .userInitiated) {
            let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                            kCGImageSourceCreateThumbnailWithTransform: true,
                                            kCGImageSourceThumbnailMaxPixelSize: 1600]
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
                return nil
            }
            return UIImage(cgImage: image).jpegData(compressionQuality: 0.85)
        }.value
    }
}

// MARK: - PhotoPage

/// 상품별 사진 목록에서 전체 화면으로 열 위치다.
private struct PhotoPage: Identifiable {

    let index: Int

    var id: Int { self.index }
}

// MARK: - AttachmentViewer

/// 한 상품에 첨부한 사진을 순서대로 넘겨 본다.
private struct AttachmentViewer: View {

    /// 작성 중인 사진 순서를 유지한다.
    let photos: [Data]
    let label: String?
    @State var index: Int
    /// 입력 상태를 유지한 채 작성 화면으로 복귀한다.
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            self.header
            self.pages
            self.indicator
        }
        .foregroundStyle(.textIconPrimaryWt)
        .background(Color.bgBk.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .accessibilityAction(.escape) { self.dismiss() }
    }

    /// 비교 투표에서는 사진을 넘겨도 상품 표시를 유지한다.
    private var header: some View {
        ZStack(alignment: .leading) {
            Text(self.label ?? "")
                .typography(.body2, weight: .semibold)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            Button { self.dismiss() } label: {
                IconView(.close, size: .s24)
                    .frame(width: Layout.close, height: Layout.close)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("사진 닫기")
        }
        .padding(.horizontal, .s4)
        .frame(height: Layout.header)
    }

    /// 썸네일에서 잘린 부분까지 원래 비율로 표시한다.
    private var pages: some View {
        TabView(selection: self.$index) {
            ForEach(self.photos.indices, id: \.self) { position in
                if let image = UIImage(data: self.photos[position]) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel("사진 \(position + 1) / \(self.photos.count)")
                        .tag(position)
                }
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    /// 첨부한 수만큼 점을 표시한다.
    private var indicator: some View {
        HStack(spacing: .s8) {
            ForEach(self.photos.indices, id: \.self) { position in
                Circle()
                    .fill(position == self.index ? Color.textIconPrimaryWt : Color.textIconSecondary)
                    .frame(width: Space.s8.rawValue, height: Space.s8.rawValue)
            }
        }
        .padding(.top, .s16)
        .padding(.bottom, .s12)
        .accessibilityHidden(true)
    }
}

// MARK: - Layout

/// 첨부 사진과 삭제 버튼의 크기다.
private enum Layout {

    static let header: CGFloat = 54
    static let close: CGFloat = 40
    static let side: CGFloat = 72
    static let badge: CGFloat = 20
}
