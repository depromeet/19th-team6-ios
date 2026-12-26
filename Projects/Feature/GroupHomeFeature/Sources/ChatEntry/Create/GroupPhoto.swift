import Foundation
import ImageIO
import UniformTypeIdentifiers

/// 사진의 방향을 반영하고 원본의 위치 정보 없이 썸네일을 만든다.
enum GroupPhoto {

    /// 축소본의 가장 긴 변에 허용하는 픽셀 수다.
    private static let maximumPixelSize = 512

    /// 원본 전체를 화면 스레드에서 디코딩하지 않도록 별도 작업에서 축소한다.
    static func thumbnail(from data: Data) async -> Data? {
        await Task.detached(priority: .userInitiated) {
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: Self.maximumPixelSize
            ]
            let output = NSMutableData()
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  CGImageSourceGetCount(source) > 0,
                  let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
                  let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1,
                                                                     nil) else {
                return nil
            }

            CGImageDestinationAddImage(destination, image, nil)
            return CGImageDestinationFinalize(destination) ? output as Data : nil
        }.value
    }
}
