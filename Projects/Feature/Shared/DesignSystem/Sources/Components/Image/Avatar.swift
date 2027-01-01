import SwiftUI

// MARK: - Avatar

/// Figma `avatar`. 동그란 프로필 이미지. 주소가 없거나 불러오기 전에는 사람 아이콘을 보여 준다.
///
/// ```swift
/// Avatar(url: profile.imageURL, size: .s40)
/// ```
public struct Avatar: View {

    /// 프로필 이미지 크기. 쓰는 크기만 둔다.
    public enum Size: CaseIterable, Sendable {

        /// 22pt.
        case s22

        /// 24pt.
        case s24

        /// 32pt.
        case s32

        /// 40pt.
        case s40

        /// 48pt.
        case s48
    }

    /// 이미지 주소. 프로필 이미지가 없으면 `nil`이다.
    private let url: URL?

    /// 크기.
    private let size: Size

    /// 주소와 크기로 프로필 이미지를 만든다.
    public init(url: URL?, size: Size) {
        self.url = url
        self.size = size
    }

    public var body: some View {
        RemoteImageView(url: self.url, placeholderIcon: .person)
            .frame(width: self.size.points, height: self.size.points)
            .clipShape(.circle)
    }
}

// MARK: - Avatar.Size

private extension Avatar.Size {

    /// 지름(pt).
    var points: CGFloat {
        switch self {
        case .s22: 22
        case .s24: 24
        case .s32: 32
        case .s40: 40
        case .s48: 48
        }
    }
}

#Preview {
    HStack(spacing: .s16) {
        ForEach(Avatar.Size.allCases, id: \.self) { size in
            Avatar(url: nil, size: size)
        }
        Avatar(url: URL(string: "https://picsum.photos/seed/avatar/200/200"), size: .s40)
    }
}
