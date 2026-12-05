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

    /// 버튼 묶음.
    case button

    /// 선택과 토글 묶음.
    case selection

    /// 입력 묶음.
    case input

    /// 리스트와 카드 묶음.
    case listAndCard

    /// 피드백 묶음.
    case feedback

    /// Foundation 항목들.
    static let foundations: [CatalogItem] = [.color, .typography, .spacing, .icon, .motion]

    /// Components 항목들.
    static let components: [CatalogItem] = [.button, .selection, .input, .listAndCard, .feedback]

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
        case .button:
            "버튼"
        case .selection:
            "선택과 토글"
        case .input:
            "입력"
        case .listAndCard:
            "리스트와 카드"
        case .feedback:
            "피드백"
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
        case .button: ButtonPage()
        case .selection: SelectionPage()
        case .input: InputPage()
        case .listAndCard: ListAndCardPage()
        case .feedback: FeedbackPage()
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
