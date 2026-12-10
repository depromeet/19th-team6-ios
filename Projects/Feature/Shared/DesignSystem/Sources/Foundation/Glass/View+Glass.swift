import SwiftUI

public extension View {

    /// iOS 26 이상에서는 Liquid Glass를, 미만에서는 지정한 배경 스타일을 적용합니다.
    ///
    /// ```swift
    /// Button {} label: { Image(icon: .plus, size: .s28) }
    ///     .frame(width: 56, height: 56)
    ///     .dsGlass(in: .circle, isInteractive: true)
    /// ```
    ///
    /// - Parameters:
    ///   - shape: 글래스와 fallback 배경의 형태.
    ///   - isClear: `true`면 clear, `false`면 regular 글래스.
    ///   - tint: 글래스에 입힐 색. `nil`이면 색을 입히지 않습니다.
    ///   - isInteractive: 터치에 반응하는 글래스인지 여부. iOS 26 이상에서는 버튼 기본 스타일을 `.plain`으로 바꿔 버튼의 눌림 효과와 겹치지 않게 합니다.
    ///   - fallbackBackground: iOS 26 미만에서 배경으로 쓸 스타일.
    func dsGlass(
        in shape: some Shape = .capsule,
        isClear: Bool = true,
        tint: Color? = nil,
        isInteractive: Bool = false,
        fallbackBackground: some ShapeStyle = .ultraThinMaterial
    ) -> some View {
        Group {
            if #available(iOS 26.0, *) {
                self.glassEffect(makeGlass(isClear: isClear, tint: tint, isInteractive: isInteractive), in: shape)
                    .plainButtonStyle(if: isInteractive)
            } else {
                self.background(fallbackBackground, in: shape)
            }
        }
    }
}

/// `isClear`, `tint`, `isInteractive` 옵션을 반영한 `Glass` 값을 만듭니다.
///
/// `@ViewBuilder` 안에서는 `var`로 값을 고쳐 가며 만들 수 없어 함수로 뗐습니다.
@available(iOS 26.0, *)
private func makeGlass(isClear: Bool, tint: Color?, isInteractive: Bool) -> Glass {
    var glass: Glass = isClear ? .clear : .regular

    if let tint {
        glass = glass.tint(tint)
    }

    if isInteractive {
        glass = glass.interactive()
    }

    return glass
}

private extension View {

    /// `condition`이 참일 때만 `.plain` 버튼 스타일을 적용합니다.
    @ViewBuilder
    func plainButtonStyle(if condition: Bool) -> some View {
        if condition {
            self.buttonStyle(.plain)
        } else {
            self
        }
    }
}
