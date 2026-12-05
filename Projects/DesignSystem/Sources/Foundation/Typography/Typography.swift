import SwiftUI
import UIKit

// MARK: - TypographyModifier

/// `typography(_:weight:)`가 쓰는 모디파이어. 글꼴, 자간, 행간을 한 번에 적용한다.
struct TypographyModifier: ViewModifier {

    /// 크기 단계.
    let scale: TypeScale

    /// 굵기.
    let weight: FontWeight

    func body(content: Content) -> some View {
        let _ = FontRegistrar.registerIfNeeded
        let extraSpacing = Self.extraLineSpacing(scale: self.scale, weight: self.weight)
        content
            .font(.custom(self.weight.postScriptName, fixedSize: self.scale.size))
            .tracking(self.scale.letterSpacing)
            .lineSpacing(extraSpacing)
            .padding(.vertical, extraSpacing / 2)
    }

    /// Figma 줄 높이와 폰트 자체 줄 높이의 차이. iOS 18에는 줄 높이 API가 없어서 이 값으로 맞춘다.
    static func extraLineSpacing(scale: TypeScale, weight: FontWeight) -> CGFloat {
        let _ = FontRegistrar.registerIfNeeded
        let fontLineHeight = UIFont(name: weight.postScriptName, size: scale.size)?.lineHeight ?? scale.size
        return max(0, scale.lineHeight - fontLineHeight)
    }
}

public extension View {

    /// DS 타이포그래피를 적용한다. 글꼴 크기, 자간, 행간은 DS가 Figma 값으로 정한다.
    /// 굵기를 생략하면 `.regular`다.
    ///
    /// ```swift
    /// Text("가계부")
    ///     .typography(.body3, weight: .semibold)
    /// ```
    func typography(_ scale: TypeScale, weight: FontWeight = .regular) -> some View {
        modifier(TypographyModifier(scale: scale, weight: weight))
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: Space.s8) {
            ForEach(TypeScale.allCases, id: \.self) { scale in
                Text("\(scale.name) 뭉치 가계부")
                    .typography(scale, weight: .semibold)
                    .background(Color.brand50)
            }
        }
        .padding(Space.s16)
    }
}
