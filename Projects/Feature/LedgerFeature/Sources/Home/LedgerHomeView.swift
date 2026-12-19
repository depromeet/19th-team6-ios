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
        NavigationStack {
            self.content
                .toolbarVisibility(.hidden, for: .navigationBar)
                // 탭바는 띄운 화면이 있는지로 루트가 정한다.
                .toolbarVisibility(self.viewModel.destination == nil ? .visible : .hidden, for: .tabBar)
                .navigationDestination(item: self.destination) { destination in
                    switch destination {
                    case let .addTransaction(viewModel):
                        AddTransactionView(viewModel: viewModel)
                    }
                }
        }
    }

    /// 띄운 화면. 화면이 닫혀 `nil`이 들어오면 VM에 알린다.
    private var destination: Binding<LedgerHomeViewModel.Destination?> {
        Binding {
            self.viewModel.destination
        } set: { destination in
            if destination == nil {
                self.viewModel.closeDestination()
            }
        }
    }

    /// 홈 본문. 캘린더와 일일 내역.
    private var content: some View {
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
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
        .background(Color.bgPrimary.ignoresSafeArea())
        .overlay(alignment: .bottomTrailing) {
            GlassAddButton(accessibilityLabel: "내역 추가", tint: .brand500) {
                self.viewModel.startAddingTransaction()
            }
            .padding([.bottom, .trailing], .s16)
        }
        .task {
            await self.viewModel.loadIfNeeded()
        }
        // 앱을 켜 둔 채 자정이 지나도 오늘이 갱신되게 한다. 백그라운드에서 날짜가 바뀌면 돌아올 때 이 알림이 온다.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            self.viewModel.updateToday()
        }
        // TODO: 토스트 등 실패 시 기획이 나오면 그걸로 교체하기
        .alert("내역을 불러오지 못했어요", isPresented: self.$viewModel.isShowingTransactionsLoadFailure) {
            Button("확인", role: .cancel) {}
        }
    }
}
