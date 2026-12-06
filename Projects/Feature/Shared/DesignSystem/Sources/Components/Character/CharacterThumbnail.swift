import SwiftUI

// MARK: - CharacterThumbnail

/// 뭉치 캐릭터 썸네일. 빈 화면, 결산 팝업 등에서 쓴다.
///
/// 캐릭터는 원래 색으로 그린다. 점선 위에 얹을 때는 `.white` 배경으로 아래 선을 가린다.
///
/// ```swift
/// CharacterThumbnail(size: .s112, background: .white)
/// ```
public struct CharacterThumbnail: View {

    /// 썸네일 크기.
    private let size: Size

    /// 썸네일 배경.
    private let background: Background

    /// 크기와 배경을 정해 썸네일을 만든다.
    public init(size: Size, background: Background = .clear) {
        self.size = size
        self.background = background
    }

    public var body: some View {
        Image("character_thumbnail", bundle: .module)
            .resizable()
            .scaledToFit()
            .frame(width: self.size.points, height: self.size.points)
            .background(self.backgroundColor)
            .accessibilityHidden(true)
    }

    /// 배경에 맞는 바탕색.
    private var backgroundColor: Color {
        switch self.background {
        case .clear:
            .clear
        case .white:
            .bgWt
        }
    }
}

// MARK: - CharacterThumbnail.Size

public extension CharacterThumbnail {

    /// 썸네일 크기. Figma에 정의된 3가지만 쓴다.
    enum Size: CaseIterable, Sendable {

        /// 72pt.
        case s72

        /// 80pt.
        case s80

        /// 112pt.
        case s112
    }
}

public extension CharacterThumbnail.Size {

    /// 한 변의 길이(pt). 썸네일 주변 위치를 맞출 때 쓴다.
    var points: CGFloat {
        switch self {
        case .s72: 72
        case .s80: 80
        case .s112: 112
        }
    }
}

// MARK: - CharacterThumbnail.Background

public extension CharacterThumbnail {

    /// 썸네일 배경.
    enum Background: CaseIterable, Sendable {

        /// 투명. Figma의 None이다.
        case clear

        /// 흰 바탕. 점선 위에 얹을 때 아래 선을 가린다.
        case white
    }
}

#Preview {
    VStack(spacing: .s16) {
        ForEach(CharacterThumbnail.Background.allCases, id: \.self) { background in
            HStack(alignment: .bottom, spacing: .s16) {
                ForEach(CharacterThumbnail.Size.allCases, id: \.self) { size in
                    CharacterThumbnail(size: size, background: background)
                }
            }
        }
    }
    .padding(.s16)
    .background(.bgSecondary)
}
