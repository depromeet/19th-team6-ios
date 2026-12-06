import SwiftUI

import DesignSystem

// MARK: - HomeCalendarCard

/// 홈의 캘린더 카드. 접으면 선택 날짜가 있는 주만, 펼치면 한 달 전체를 보여 준다.
struct HomeCalendarCard: View {

    /// 홈 상태.
    let viewModel: LedgerHomeViewModel

    /// 요일 줄에 쓰는 이름. 일요일부터.
    private static let weekdaySymbols = ["일", "월", "화", "수", "목", "금", "토"]

    var body: some View {
        VStack(spacing: .s16) {
            self.header

            VStack(spacing: .s12) {
                HStack(spacing: 0) {
                    ForEach(Self.weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .typography(.caption1)
                            .foregroundStyle(.textIconTertiary)
                            .frame(maxWidth: .infinity)
                    }
                }

                ForEach(Array(self.viewModel.visibleWeeks.enumerated()), id: \.offset) { _, week in
                    self.weekRow(week)
                }
            }

            Button {
                withAnimation(.easeInOut(duration: Constant.Animation.expandDuration)) {
                    self.viewModel.toggleExpansion()
                }
            } label: {
                IconView(.chevronDown, size: .s20)
                    .foregroundStyle(.textIconTertiary)
                    .rotationEffect(.degrees(self.viewModel.isExpanded ? Constant.Layout.expandedChevronRotation : 0))
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s20)
        .padding(.bottom, .s12)
        .background(RoundedRectangle(cornerRadius: .r20).fill(.bgWt))
    }

    /// 연월과 주 이동 버튼. 펼친 상태에서는 주 이동 버튼을 숨긴다.
    private var header: some View {
        HStack {
            HStack(spacing: .s4) {
                Text("\(String(self.viewModel.displayedYear)). \(self.viewModel.displayedMonth)")
                    .typography(.body1, weight: .semibold)

                IconView(.chevronDown, size: .s20)
            }
            .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            if !self.viewModel.isExpanded {
                HStack(spacing: .s16) {
                    Button {
                        Task { await self.viewModel.moveToPreviousWeek() }
                    } label: {
                        IconView(.chevronLeft, size: .s24)
                            .foregroundStyle(.textIconPrimaryBk)
                    }

                    Button {
                        Task { await self.viewModel.moveToNextWeek() }
                    } label: {
                        IconView(.chevronRight, size: .s24)
                            .foregroundStyle(self.viewModel.canMoveToNextWeek ? .textIconPrimaryBk : .textIconTertiary)
                    }
                    .disabled(!self.viewModel.canMoveToNextWeek)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// 한 주 7칸. 그 달이 아닌 칸은 비워 둔다.
    private func weekRow(_ week: [Date?]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                if let date {
                    CalendarDayCell(
                        day: self.viewModel.calendar.component(.day, from: date),
                        style: self.style(for: date),
                        isSelected: self.viewModel.calendar.isDate(date, inSameDayAs: self.viewModel.selectedDate),
                        summary: self.viewModel.dailyAchievement(on: date)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        Task { await self.viewModel.selectDate(date) }
                    }
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: Constant.Layout.blankCellHeight)
                }
            }
        }
    }

    /// 날짜 칸 모양을 정한다. 오늘은 달성 여부와 상관없이 오늘로 보인다.
    private func style(for date: Date) -> CalendarDayCell.Style {
        if self.viewModel.calendar.isDate(date, inSameDayAs: self.viewModel.today) {
            return .today
        }

        if self.viewModel.isFuture(date) {
            return .future
        }

        return self.viewModel.dailyAchievement(on: date)?.isAchieved == true ? .achieved : .past
    }
}

// MARK: - Constant

/// 홈 캘린더 카드의 Figma 값.
private enum Constant {

    enum Layout {

        static let expandedChevronRotation: Double = 180
        static let blankCellHeight: CGFloat = 1
    }

    enum Animation {

        static let expandDuration: Double = 0.25
    }
}
