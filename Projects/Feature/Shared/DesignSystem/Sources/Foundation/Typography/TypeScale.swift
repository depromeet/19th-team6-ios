import CoreGraphics

// MARK: - TypeScale

/// Figma 타이포그래피의 크기 단계. 크기·행간·자간 값은 DS 안에만 두고 밖으로 내보내지 않는다.
public enum TypeScale: CaseIterable, Sendable {

    /// 56 / 72 · -1.68.
    case display1

    /// 44 / 56 · -1.32.
    case display2

    /// 40 / 52 · -1.0.
    case display3

    /// 36 / 48 · -0.9.
    case heading

    /// 32 / 44 · -0.9.
    case title1

    /// 28 / 36 · -0.56.
    case title2

    /// 24 / 32 · -0.48.
    case title3

    /// 20 / 28 · -0.4.
    case body1

    /// 18 / 24 · -0.27.
    case body2

    /// 16 / 24 · -0.24.
    case body3

    /// 14 / 20 · -0.14.
    case caption1

    /// 12 / 16 · 0.
    case caption2

    /// 10 / 16 · 0.
    case caption3
}

extension TypeScale {

    /// 폰트 크기(pt).
    var size: CGFloat {
        switch self {
        case .display1: 56
        case .display2: 44
        case .display3: 40
        case .heading: 36
        case .title1: 32
        case .title2: 28
        case .title3: 24
        case .body1: 20
        case .body2: 18
        case .body3: 16
        case .caption1: 14
        case .caption2: 12
        case .caption3: 10
        }
    }

    /// 한 줄 높이(pt). Figma line height 값.
    var lineHeight: CGFloat {
        switch self {
        case .display1: 72
        case .display2: 56
        case .display3: 52
        case .heading: 48
        case .title1: 44
        case .title2: 36
        case .title3: 32
        case .body1: 28
        case .body2: 24
        case .body3: 24
        case .caption1: 20
        case .caption2: 16
        case .caption3: 16
        }
    }

    /// 자간(pt). Figma letter spacing 값.
    var letterSpacing: CGFloat {
        switch self {
        case .display1: -1.68
        case .display2: -1.32
        case .display3: -1.0
        case .heading: -0.9
        case .title1: -0.9
        case .title2: -0.56
        case .title3: -0.48
        case .body1: -0.4
        case .body2: -0.27
        case .body3: -0.24
        case .caption1: -0.14
        case .caption2: 0
        case .caption3: 0
        }
    }

    /// 데모와 미리보기에 보여 줄 이름.
    var name: String {
        switch self {
        case .display1: "display1"
        case .display2: "display2"
        case .display3: "display3"
        case .heading: "heading"
        case .title1: "title1"
        case .title2: "title2"
        case .title3: "title3"
        case .body1: "body1"
        case .body2: "body2"
        case .body3: "body3"
        case .caption1: "caption1"
        case .caption2: "caption2"
        case .caption3: "caption3"
        }
    }
}

// MARK: - FontWeight

/// Pretendard 굵기. Figma는 세 가지만 쓴다.
public enum FontWeight: CaseIterable, Sendable {

    /// SemiBold 600.
    case semibold

    /// Medium 500.
    case medium

    /// Regular 400.
    case regular
}

extension FontWeight {

    /// 정적 폰트 파일의 PostScript 이름.
    var postScriptName: String {
        switch self {
        case .semibold: "Pretendard-SemiBold"
        case .medium: "Pretendard-Medium"
        case .regular: "Pretendard-Regular"
        }
    }
}
