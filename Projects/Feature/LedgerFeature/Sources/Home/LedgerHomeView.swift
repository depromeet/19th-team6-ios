import SwiftUI
import UIKit

import DesignSystem

// MARK: - LedgerHomeView

/// 가계부 탭의 홈 화면. 지금은 캘린더와 선택 날짜의 내역만 있다.
public struct LedgerHomeView: View {

    /// 홈 상태.
    @State private var viewModel: LedgerHomeViewModel

    /// 홈 화면을 만든다.
    public init(viewModel: LedgerHomeViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: .s12) {
                HomeCalendarCard(viewModel: self.viewModel)

                DailyTransactionsCard(
                    date: self.viewModel.selectedDate,
                    loadState: self.viewModel.transactionsLoadState,
                    onRetry: { Task { await self.viewModel.loadIfNeeded() } }
                )
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s12)
        }
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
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
