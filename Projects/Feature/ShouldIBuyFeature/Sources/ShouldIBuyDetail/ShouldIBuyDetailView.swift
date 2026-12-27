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
        ScrollView {
            if let summary = self.viewModel.post.summary {
                self.content(summary)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color.bgWt)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                self.navigationLeading
            }
            .dsGlassHidden()
        }
        .toolbar(.hidden, for: .tabBar)
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .refreshable {
            await self.viewModel.reload()
        }
    }

    /// 글과 댓글 수.
    private func content(_ summary: ShouldIBuySummary) -> some View {
        // TODO: 상세 화면 PR에서 글과 댓글 영역의 디자인으로 바꾼다.
        VStack(alignment: .leading, spacing: .s16) {
            Text(summary.shouldIBuy.title)
                .typography(.body2, weight: .semibold)
            if let content = summary.shouldIBuy.content {
                Text(content)
                    .typography(.body3)
            }
            if let commentCount = self.viewModel.comments.commentCount {
                Text("댓글 \(commentCount)")
                    .typography(.body3)
            }
        }
        .foregroundStyle(.textIconPrimaryBk)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.s16)
    }

    /// 뒤로가기 버튼과 화면 제목.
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
