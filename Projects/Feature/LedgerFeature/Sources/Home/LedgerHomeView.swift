import SwiftUI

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
                    expenses: self.viewModel.expenses,
                    incomes: self.viewModel.incomes,
                    totalExpense: self.viewModel.dailyExpense
                )
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s12)
        }
        .background(Color.bgPrimary.ignoresSafeArea())
        .task {
            await self.viewModel.loadIfNeeded()
        }
        // TODO: 토스트 등 실패 시 기획이 나오면 그걸로 교체하기
        .alert("내역을 불러오지 못했어요", isPresented: self.$viewModel.isShowingTransactionsLoadFailure) {
            Button("확인", role: .cancel) {}
        }
    }
}
