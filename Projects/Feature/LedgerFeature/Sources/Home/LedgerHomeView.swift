import SwiftUI
import UIKit

import DesignSystem

// MARK: - LedgerHomeView

/// 가계부 탭의 홈 화면. 예산 요약 카드, 캘린더, 선택 날짜의 내역을 위에서부터 보여 준다.
public struct LedgerHomeView: View {

    /// 홈 상태.
    @State private var viewModel: LedgerHomeViewModel

    /// 스크롤 화면에서 안전 영역과 `+` 버튼 자리를 뺀 높이. 재기 전이면 0이다.
    @State private var visibleHeight: CGFloat = 0

    /// 홈 화면을 만든다.
    public init(viewModel: LedgerHomeViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: .s12) {
                BudgetSummaryCard(viewModel: self.viewModel)

                VStack(spacing: .s12) {
                    HomeCalendarCard(viewModel: self.viewModel)

                    DailyTransactionsCard(
                        date: self.viewModel.selectedDate,
                        loadState: self.viewModel.transactionsLoadState,
                        onRetry: { Task { await self.viewModel.loadIfNeeded() } }
                    )
                }
                // 내역이 적은 날에도 캘린더가 맨 위에 닿을 때까지 스크롤되게 해, 날짜를 바꿀 때 위로 밀리지 않게 한다.
                .frame(minHeight: max(self.visibleHeight - Space.s12.rawValue * 2, 0), alignment: .top)
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s12)
        }
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.containerSize.height
        } action: { _, height in
            self.visibleHeight = height
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .task {
            await self.viewModel.loadIfNeeded()
        }
        // 앱을 켜 둔 채 자정이 지나도 오늘이 갱신되게 한다. 백그라운드에서 날짜가 바뀌면 돌아올 때 이 알림이 온다.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            self.viewModel.updateToday()
            // 달이 바뀌었으면 새 달의 내역과 목표가 필요하다.
            Task { await self.viewModel.loadIfNeeded() }
        }
    }
}
