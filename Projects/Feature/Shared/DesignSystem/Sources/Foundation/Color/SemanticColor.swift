import SwiftUI

/// Figma Semantic 변수(`text_icon/*`, `bg/*`, `border/*`, `brand/*`)와 1:1로 맞춘 색.
/// `.foregroundStyle(.textIconSecondary)`, `.background(.bgSecondary)`처럼 쓴다.
/// SwiftUI의 `.primary`, `.secondary`와 겹치지 않도록 그룹 이름을 앞에 붙였다.
public extension ShapeStyle where Self == Color {

    // MARK: - text_icon

    /// `text_icon/primary_bk` #121212. 기본 글자·아이콘.
    static var textIconPrimaryBk: Color { Primitive.gray900 }

    /// `text_icon/primary_wt` #FFFFFF. 진한 배경 위 글자·아이콘.
    static var textIconPrimaryWt: Color { Primitive.white }

    /// `text_icon/secondary` #666666. 보조 글자·아이콘.
    static var textIconSecondary: Color { Primitive.gray600 }

    /// `text_icon/tertiary` #AAAAAA. 비활성·안내 글자, 화살표 아이콘.
    static var textIconTertiary: Color { Primitive.gray400 }

    /// `text_icon/danger` #C5313D. 위험·반대 글자·아이콘.
    static var textIconDanger: Color { Primitive.statusRed500 }

    /// `text_icon/warning` #E8BD45. 주의 글자.
    static var textIconWarning: Color { Primitive.statusYellow500 }

    // MARK: - bg

    /// `bg/wt` #FFFFFF. 카드·시트 배경.
    static var bgWt: Color { Primitive.white }

    /// `bg/primary` #F7F7F7. 화면 배경, 입력창 눌림 배경.
    static var bgPrimary: Color { Primitive.gray50 }

    /// `bg/secondary` #F2F2F2. Secondary 버튼, 눌림 하이라이트 배경.
    static var bgSecondary: Color { Primitive.gray100 }

    /// `bg/teritary` #E4E4E4. Figma 변수 이름의 오타를 코드에서는 `tertiary`로 고쳤다.
    static var bgTertiary: Color { Primitive.gray200 }

    /// `bg/disabled` #CCCCCC. 비활성 배경, 꺼진 스위치 트랙.
    static var bgDisabled: Color { Primitive.gray300 }

    /// `bg/bk` #121212. 진한 배경.
    static var bgBk: Color { Primitive.gray900 }

    /// `bg/danger_subtle` #FBF0F1. 옅은 위험 배경.
    static var bgDangerSubtle: Color { Primitive.statusRed50 }

    /// `bg/danger` #C5313D. 삭제처럼 되돌릴 수 없는 동작의 배경, 안 샀어요 표시.
    static var bgDanger: Color { Primitive.statusRed500 }

    /// `bg/warning` #E8BD45. 주의 배경.
    static var bgWarning: Color { Primitive.statusYellow500 }

    // MARK: - border

    /// `border/default` #CCCCCC. 입력창 테두리.
    static var borderDefault: Color { Primitive.gray300 }

    /// `border/strong` #666666. 고른 항목의 진한 테두리.
    static var borderStrong: Color { Primitive.gray600 }

    /// `border/subtle` #F2F2F2. 구분선.
    static var borderSubtle: Color { Primitive.gray100 }

    /// `border/subtle-light` #F2F2F2. 카드 테두리, 옅은 구분선.
    static var borderSubtleLight: Color { Primitive.gray100 }

    // MARK: - brand

    /// `brand/50` #F2F9F6.
    static var brand50: Color { Primitive.brand50 }

    /// `brand/100` #E7F9F0.
    static var brand100: Color { Primitive.brand100 }

    /// `brand/200` #CFF1E1.
    static var brand200: Color { Primitive.brand200 }

    /// `brand/500` #4DA984. 주요 동작.
    static var brand500: Color { Primitive.brand500 }

    /// `brand/600` #389176. 주요 동작 눌림, 활성 글자.
    static var brand600: Color { Primitive.brand600 }

    /// `brand/700` #267968. 진한 강조.
    static var brand700: Color { Primitive.brand700 }

    /// `brand/800` #18625A.
    static var brand800: Color { Primitive.brand800 }
}
