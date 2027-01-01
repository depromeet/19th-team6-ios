import Foundation
import ImageIO
import UniformTypeIdentifiers

/// 사진의 방향을 반영하고 원본의 위치 정보 없이 썸네일을 만든다.
public enum PhotoThumbnail {

    /// 원본 전체를 화면 스레드에서 디코딩하지 않도록 별도 작업에서 축소한다.
    public static func jpeg(from data: Data, maximumPixelSize: Int, quality: CGFloat? = nil) async -> Data? {
        await Task.detached(priority: .userInitiated) {
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize
            ]
            let output = NSMutableData()
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  CGImageSourceGetCount(source) > 0,
                  let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
                  let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1,
                                                                     nil) else {
                return nil
            }

            let properties = quality.map { [kCGImageDestinationLossyCompressionQuality: $0] as CFDictionary }
            CGImageDestinationAddImage(destination, image, properties)
            return CGImageDestinationFinalize(destination) ? output as Data : nil
        }.value
    }
}
