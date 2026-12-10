import SwiftUI
import UIKit

import DesignSystem

// MARK: - LedgerHomeView

/// 가계부 탭의 홈 화면. 지금은 캘린더와 선택 날짜의 내역만 있다.
public struct LedgerHomeView: View {

    /// 홈 상태.
    @State private var viewModel: LedgerHomeViewModel

    private let onAddTransaction: (() -> Void)?

    /// 목표 금액 시트를 띄웠는지.
    @State private var isShowingGoalSheet = false

    /// 목표 금액 시트의 내용 높이.
    @State private var goalSheetHeight: CGFloat = 0

    /// 홈 아래에 띄울 토스트 글자.
    @State private var toastMessage: String?

    /// 홈 화면을 만든다.
    public init(viewModel: LedgerHomeViewModel, onAddTransaction: (() -> Void)? = nil) {
        self._viewModel = State(initialValue: viewModel)
        self.onAddTransaction = onAddTransaction
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                LedgerSummaryHeader(viewModel: self.viewModel) {
                    self.isShowingGoalSheet = true
                } onTapUnavailable: {
                    self.toastMessage = "준비 중이에요"
                }

                VStack(spacing: .s12) {
                    HomeCalendarCard(viewModel: self.viewModel)

                    DailyTransactionsCard(
                        expenses: self.viewModel.expenses,
                        incomes: self.viewModel.incomes,
                        totalExpense: self.viewModel.dailyExpense,
                        justAddedIDs: self.viewModel.justAddedIDs
                    )
                }
                .padding(.horizontal, .s16)
                .padding(.vertical, .s16)
            }
        }
        .safeAreaPadding(.bottom, self.onAddTransaction == nil ? 0 : GlassAddButton.diameter + Space.s16.rawValue)
        .background(Color.bgPrimary.ignoresSafeArea())
        .overlay(alignment: .bottomTrailing) {
            if let onAddTransaction = self.onAddTransaction {
                GlassAddButton(accessibilityLabel: "내역 추가", tint: .brand500, action: onAddTransaction)
                    .padding([.bottom, .trailing], .s16)
            }
        }
        .sheet(isPresented: self.$isShowingGoalSheet) {
            GoalSettingSheet(
                currentAmount: self.viewModel.currentBudget?.amount ?? 0,
                month: self.viewModel.currentMonth,
                numberOfDays: self.viewModel.currentMonthDays
            ) { amount in
                let month = self.viewModel.currentMonth
                Task {
                    await self.viewModel.changeMonthlyGoal(to: amount)
                    self.toastMessage = "\(month)월 목표를 \(amount.formatted())원으로 바꿨어요"
                }
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                self.goalSheetHeight = height
            }
            .presentationDetents([.height(max(self.goalSheetHeight, 300))])
            .presentationCornerRadius(24)
            .presentationBackground(.bgWt)
        }
        .dsToast(self.$toastMessage)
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
