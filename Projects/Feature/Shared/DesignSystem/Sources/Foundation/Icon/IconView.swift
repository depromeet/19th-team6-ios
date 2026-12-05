import SwiftUI

// MARK: - IconSize

/// 아이콘 크기. Figma Usage에 따라 이 9가지만 쓴다.
public enum IconSize: CaseIterable, Sendable {

    /// 12pt.
    case s12

    /// 16pt.
    case s16

    /// 18pt.
    case s18

    /// 20pt.
    case s20

    /// 24pt. 원본 크기.
    case s24

    /// 28pt.
    case s28

    /// 32pt.
    case s32

    /// 40pt.
    case s40

    /// 48pt.
    case s48
}

extension IconSize {

    /// 한 변의 길이(pt).
    var points: CGFloat {
        switch self {
        case .s12: 12
        case .s16: 16
        case .s18: 18
        case .s20: 20
        case .s24: 24
        case .s28: 28
        case .s32: 32
        case .s40: 40
        case .s48: 48
        }
    }
}

// MARK: - IconView

/// 아이콘 하나를 정해진 크기로 그리는 뷰.
///
/// ```swift
/// IconView(.bell, size: .s24)
///     .foregroundStyle(.textIconSecondary)
/// ```
public struct IconView: View {

    /// `Icons.xcassets`의 에셋 이름.
    private let assetName: String

    /// 그릴 크기.
    private let size: IconSize

    /// UI 아이콘을 만든다.
    public init(_ icon: Icon, size: IconSize) {
        self.assetName = icon.rawValue
        self.size = size
    }

    /// 카테고리 아이콘을 만든다.
    public init(_ icon: CategoryIcon, size: IconSize) {
        self.assetName = icon.rawValue
        self.size = size
    }

    /// DS 내부 에셋(체크박스 등)을 이름으로 그린다.
    init(assetName: String, size: IconSize) {
        self.assetName = assetName
        self.size = size
    }

    public var body: some View {
        Image(self.assetName, bundle: .module)
            .resizable()
            .scaledToFit()
            .frame(width: self.size.points, height: self.size.points)
            .accessibilityHidden(true)
    }
}

#Preview {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))], spacing: Space.s16.rawValue) {
            ForEach(Icon.allCases, id: \.self) { icon in
                IconView(icon, size: .s24)
            }
            ForEach(CategoryIcon.allCases, id: \.self) { icon in
                IconView(icon, size: .s32)
            }
        }
        .padding(.s16)
        .foregroundStyle(.textIconPrimaryBk)
    }
}
