import SwiftUI

/// 디자인 시스템 안에서만 쓰는 원시 색 팔레트.
/// 값은 `Colors.xcassets`에 있고, Feature는 이 값을 직접 쓰지 않고 Semantic 색(`.textIconPrimaryBk` 등)을 쓴다.
enum Primitive {

    /// 흰색 #FFFFFF.
    static let white = color("white")

    /// 회색 50 #F7F7F7.
    static let gray50 = color("gray50")

    /// 회색 100 #F2F2F2.
    static let gray100 = color("gray100")

    /// 회색 200 #E4E4E4.
    static let gray200 = color("gray200")

    /// 회색 300 #CCCCCC.
    static let gray300 = color("gray300")

    /// 회색 400 #AAAAAA.
    static let gray400 = color("gray400")

    /// 회색 600 #666666.
    static let gray600 = color("gray600")

    /// 회색 900 #171717.
    static let gray900 = color("gray900")

    /// 브랜드 50 #F3FAF3.
    static let brand50 = color("brand50")

    /// 브랜드 100 #E4F5E3.
    static let brand100 = color("brand100")

    /// 브랜드 200 #C4ECC3.
    static let brand200 = color("brand200")

    /// 브랜드 500 #2FBC3C.
    static let brand500 = color("brand500")

    /// 브랜드 600 #0B8C20.
    static let brand600 = color("brand600")

    /// 브랜드 700 #037016.
    static let brand700 = color("brand700")

    /// 브랜드 800 #02550E.
    static let brand800 = color("brand800")

    /// 파랑 50 #ECF0FD. status_badge "투표중" 배경. Figma 변수가 아직 없다.
    static let blue50 = color("blue50")

    /// 파랑 600 #4668C4. status_badge "투표중" 글자. Figma 변수가 아직 없다.
    static let blue600 = color("blue600")

    /// 빨강 50 #FDECEC. status_badge "구매 안 함" 배경. Figma 변수가 아직 없다.
    static let red50 = color("red50")

    /// 빨강 600 #C44646. status_badge "구매 안 함" 글자. Figma 변수가 아직 없다.
    static let red600 = color("red600")

    /// 상태 빨강 50 #FEF5F4.
    static let statusRed50 = color("statusRed50")

    /// 상태 빨강 500 #D91F2B.
    static let statusRed500 = color("statusRed500")

    /// 상태 빨강 600 #A50017. 실패 토스트 아이콘.
    static let statusRed600 = color("statusRed600")

    /// 상태 노랑 500 #FFBF1A.
    static let statusYellow500 = color("statusYellow500")

    /// 상태 노랑 600 #BE8D01.
    static let statusYellow600 = color("statusYellow600")

    /// 카테고리 주황 100 #FFEBE3.
    static let categoryOrange100 = color("categoryOrange100")

    /// 카테고리 갈색 100 #F5EAE3.
    static let categoryBrown100 = color("categoryBrown100")

    /// 카테고리 초록 100 #E4F5E3.
    static let categoryGreen100 = color("categoryGreen100")

    /// 카테고리 노랑 100 #FCF3E1.
    static let categoryYellow100 = color("categoryYellow100")

    /// 카테고리 빨강 100 #FFE7E5.
    static let categoryRed100 = color("categoryRed100")

    /// 카테고리 하늘 100 #E3F3FE.
    static let categorySky100 = color("categorySky100")

    /// 카테고리 청록 100 #E3F5F2.
    static let categoryTeal100 = color("categoryTeal100")

    /// 카테고리 파랑 100 #E3EDFF.
    static let categoryBlue100 = color("categoryBlue100")

    /// 카테고리 보라 100 #F3E7FF.
    static let categoryPurple100 = color("categoryPurple100")

    /// 카테고리 남색 100 #E6E9FF.
    static let categoryIndigo100 = color("categoryIndigo100")

    /// 카테고리 분홍 100 #FFE8ED.
    static let categoryPink100 = color("categoryPink100")

    /// 이름으로 `Colors.xcassets`의 색을 읽는다.
    private static func color(_ name: String) -> Color {
        Color(name, bundle: .module)
    }
}
