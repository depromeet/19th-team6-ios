import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            if let summary = self.viewModel.post.summary {
                self.content(summary)
            } else {
                // TODO: 화면 상태와 에러 처리 PR에서 로딩과 실패 화면을 넣는다.
                Color.clear
            }
        }
        .background(Color.bgWt)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        .toolbar(.hidden, for: .tabBar)
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .refreshable {
            await self.viewModel.reload()
        }
    }

    // MARK: 글

    /// 글 영역.
    private func content(_ summary: ShouldIBuySummary) -> some View {
        ScrollView {
            ShouldIBuyPostSection(viewModel: self.viewModel.post, summary: summary)
        }
    }

    // MARK: 툴바

    /// 뒤로가기 버튼과 제목.
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            self.navigationLeading
        }
        .dsGlassHidden()
    }

    /// 뒤로가기 버튼과 그 옆의 화면 제목.
    private var navigationLeading: some View {
        HStack(spacing: .s8) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                self.viewModel.close()
            }
            Text(self.viewModel.post.screenTitle)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .fixedSize()
        }
    }
}
