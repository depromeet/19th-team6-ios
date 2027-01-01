import SwiftUI

import DesignSystem

// MARK: - CalendarPager

/// 캘린더를 페이지로 늘어놓고 옆으로 밀어 넘긴다. 페이지에 무엇을 그리고 얼마나 높은지는 쓰는 쪽이 정하고, 캘린더 높이는 보이는 페이지를 따른다.
struct CalendarPager<Page: Hashable, Content: View>: View {

    /// 넘길 수 있는 페이지. 이른 것부터.
    let pages: [Page]

    /// 선택 날짜가 있는 페이지.
    let selectedPage: Page

    /// 페이지의 높이.
    let pageHeight: (Page) -> CGFloat

    /// 페이지의 내용.
    let content: (Page) -> Content

    /// 손으로 넘긴 스크롤이 다른 페이지에서 멈췄을 때 그 페이지를 넘긴다.
    let onPageChange: (Page) -> Void

    /// 지금 보이는 페이지.
    @State private var visiblePage: Page?

    /// 캘린더의 높이. 보이는 페이지가 바뀌면 그 페이지의 높이로 바꾼다.
    @State private var height: CGFloat

    /// 스크롤 중인지. 스크롤 중에는 선택 페이지가 바뀌어도 스크롤 위치를 건드리지 않는다.
    @State private var isScrolling = false

    /// 시스템 "동작 줄이기" 설정. 켜져 있으면 높이가 애니메이션 없이 바뀐다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 선택 날짜가 있는 페이지에서 시작하는 캘린더를 만든다.
    init(
        pages: [Page],
        selectedPage: Page,
        pageHeight: @escaping (Page) -> CGFloat,
        @ViewBuilder content: @escaping (Page) -> Content,
        onPageChange: @escaping (Page) -> Void
    ) {
        self.pages = pages
        self.selectedPage = selectedPage
        self.pageHeight = pageHeight
        self.content = content
        self.onPageChange = onPageChange
        self._visiblePage = State(initialValue: selectedPage)
        self._height = State(initialValue: pageHeight(selectedPage))
    }

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: 0) {
                ForEach(self.pages, id: \.self) { page in
                    self.content(page)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: self.$visiblePage)
        .frame(height: self.height)
        // 스크롤 위치까지 애니메이션되지 않도록 높이만 따로 바꾼다.
        .onChange(of: self.visiblePage) { _, page in
            withAnimation(Motion.expand.animation(reduceMotion: self.reduceMotion)) {
                self.height = self.pageHeight(page ?? self.selectedPage)
            }
        }
        // 날짜를 다른 곳에서 고르면(월 선택 시트 등) 그 페이지로 맞춘다.
        .onChange(of: self.selectedPage) { _, page in
            // 앞 스크롤의 선택이 늦게 반영될 때 지금 넘기는 중인 스크롤을 되돌리지 않는다.
            if !self.isScrolling, self.visiblePage != page {
                self.visiblePage = page
            }
        }
        // 손으로 넘긴 스크롤이 멈췄을 때만 알린다. 처음 나타날 때의 멈춤과 제자리로 돌아온 스크롤은 무시한다.
        .onScrollPhaseChange { oldPhase, newPhase in
            self.isScrolling = newPhase != .idle

            guard oldPhase != .idle, newPhase == .idle,
                  let page = self.visiblePage, page != self.selectedPage else {
                return
            }

            self.onPageChange(page)
        }
    }
}
