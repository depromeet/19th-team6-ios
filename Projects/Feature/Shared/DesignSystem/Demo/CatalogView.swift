import SwiftUI

import DesignSystem

// MARK: - CatalogView

/// 데모 앱 첫 화면. Figma Design System 페이지 순서대로 항목을 나열한다.
struct CatalogView: View {

    var body: some View {
        NavigationStack {
            List {
                Section("Foundation") {
                    ForEach(CatalogItem.foundations) { item in
                        NavigationLink(item.title, value: item)
                    }
                }
                Section("Components") {
                    ForEach(CatalogItem.components) { item in
                        NavigationLink(item.title, value: item)
                    }
                }
            }
            .navigationTitle("Design System")
            .navigationDestination(for: CatalogItem.self) { item in
                item.page
                    .navigationTitle(item.title)
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

// MARK: - CatalogItem

/// 카탈로그에 나오는 항목 하나.
enum CatalogItem: String, CaseIterable {

    /// 색 토큰.
    case color

    /// 타이포그래피.
    case typography

    /// 간격과 모서리.
    case spacing

    /// 아이콘.
    case icon

    /// 모션.
    case motion

    /// 글래스.
    case glass

    /// 버튼 묶음.
    case button

    /// 내비게이션 바의 뒤로 가기와 제목.
    case toolbar

    /// 선택과 토글 묶음.
    case selection

    /// 입력칸.
    case inputField

    /// 원격 이미지와 프로필 이미지.
    case image

    /// 캐릭터 썸네일.
    case character

    /// 투표 버튼.
    case vote

    /// 말풍선.
    case tooltip

    /// 토스트.
    case toast

    /// 불러오는 동안의 자리 표시.
    case skeleton

    /// 빈 화면과 연결 오류 안내.
    case emptyState

    /// 카드 캐러셀.
    case cardCarousel

    /// 스크롤 끝 흐림.
    case scroll

    /// 알럿.
    case alert

    /// 시트.
    case sheet

    /// Foundation 항목들.
    static let foundations: [CatalogItem] = [.color, .typography, .spacing, .icon, .motion, .glass]

    /// Components 항목들.
    static let components: [CatalogItem] = [
        .button,
        .toolbar,
        .selection,
        .inputField,
        .image,
        .character,
        .vote,
        .tooltip,
        .toast,
        .skeleton,
        .emptyState,
        .cardCarousel,
        .scroll,
        .alert,
        .sheet
    ]

    /// 목록에 보이는 이름.
    var title: String {
        switch self {
        case .color:
            "색"
        case .typography:
            "타이포그래피"
        case .spacing:
            "간격 · 모서리"
        case .icon:
            "아이콘"
        case .motion:
            "모션"
        case .glass:
            "글래스"
        case .button:
            "버튼"
        case .toolbar:
            "상단 바"
        case .selection:
            "선택과 토글"
        case .inputField:
            "입력칸"
        case .image:
            "이미지"
        case .character:
            "캐릭터 썸네일"
        case .vote:
            "투표 버튼"
        case .tooltip:
            "말풍선"
        case .toast:
            "토스트"
        case .skeleton:
            "스켈레톤"
        case .emptyState:
            "빈 화면 안내"
        case .cardCarousel:
            "카드 캐러셀"
        case .scroll:
            "스크롤"
        case .alert:
            "알럿"
        case .sheet:
            "시트"
        }
    }
}

// MARK: - Page

extension CatalogItem {

    /// 항목을 눌렀을 때 보여 줄 화면.
    @ViewBuilder
    var page: some View {
        switch self {
        case .color: ColorPage()
        case .typography: TypographyPage()
        case .spacing: SpacingPage()
        case .icon: IconPage()
        case .motion: MotionPage()
        case .glass: GlassPage()
        case .button: ButtonPage()
        case .toolbar: ToolbarPage()
        case .selection: SelectionPage()
        case .inputField: InputFieldPage()
        case .image: ImagePage()
        case .character: CharacterPage()
        case .vote: VotePage()
        case .tooltip: TooltipPage()
        case .toast: ToastPage()
        case .skeleton: SkeletonPage()
        case .emptyState: EmptyStatePage()
        case .cardCarousel: CardCarouselPage()
        case .scroll: ScrollPage()
        case .alert: AlertPage()
        case .sheet: SheetPage()
        }
    }
}

// MARK: - Identifiable

extension CatalogItem: Identifiable {

    /// 목록 식별자.
    var id: String {
        rawValue
    }
}

#Preview {
    CatalogView()
}
