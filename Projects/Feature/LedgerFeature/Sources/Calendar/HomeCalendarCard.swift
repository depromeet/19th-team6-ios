import SwiftUI

import DesignSystem
import FoundationExtension

// MARK: - HomeCalendarCard

/// 홈의 캘린더 카드. 접으면 선택 날짜가 있는 주만, 펼치면 한 달 전체를 보여 준다.
struct HomeCalendarCard: View {

    /// 홈 상태.
    let viewModel: LedgerHomeViewModel

    /// 요일 줄에 쓰는 이름. 일요일부터.
    private static let weekdaySymbols = ["일", "월", "화", "수", "목", "금", "토"]

    /// 캘린더를 한 달 전체로 펼쳤는지. 접혀 있으면 선택 날짜가 있는 주만 보인다.
    @State private var isExpanded = false

    /// 월 선택 바텀시트를 띄웠는지.
    @State private var isMonthPickerPresented = false

    /// 시스템 "동작 줄이기" 설정. 켜져 있으면 캘린더가 애니메이션 없이 펼쳐지고 접힌다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: .s8) {
            self.header
                .padding(.bottom, .s4)

            VStack(spacing: .s8) {
                HStack(spacing: 0) {
                    ForEach(Self.weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .typography(.caption2, weight: .medium)
                            .foregroundStyle(.textIconSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }

                if self.isExpanded {
                    self.monthPager
                } else {
                    self.weekPager
                }
            }

            Button {
                withAnimation(Motion.expand.animation(reduceMotion: self.reduceMotion)) {
                    self.isExpanded.toggle()
                }
            } label: {
                IconView(.chevronFlatDown, size: .s24)
                    .foregroundStyle(.textIconTertiary)
                    .rotationEffect(.degrees(self.isExpanded ? Layout.expandedChevronRotation : 0))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, .s4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.dsPlain)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .background {
            RoundedRectangle(cornerRadius: .r20)
                .fill(.bgWt)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        }
        .sheet(isPresented: self.$isMonthPickerPresented) {
            self.monthPicker
        }
    }

    /// 연월. 누르면 월 선택 시트를 띄운다.
    private var header: some View {
        Button {
            self.isMonthPickerPresented = true
        } label: {
            HStack(spacing: .s4) {
                Text("\(String(self.viewModel.displayedMonth.year)). \(self.viewModel.displayedMonth.month)")
                    .typography(.body3, weight: .semibold)

                IconView(.chevronDown, size: .s18)
            }
            .foregroundStyle(.textIconPrimaryBk)
        }
        .buttonStyle(.dsPlain)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 월 선택 바텀시트. 고른 달은 VM에 넘긴다.
    private var monthPicker: some View {
        DateWheelSheet(selectedDate: self.viewModel.selectedDate, showsDay: false) { date in
            Task { await self.viewModel.selectMonth(containing: date) }
        }
    }

    /// 접힌 캘린더. 한 주씩 넘기고, 넘긴 주의 같은 요일을 고른다.
    private var weekPager: some View {
        CalendarPager(
            pages: self.viewModel.pageableWeekStarts,
            selectedPage: self.viewModel.selectedWeekStart,
            pageHeight: { _ in CalendarDayCell.height },
            content: { self.weekRow(MonthGrid.week(containing: $0)) }
        ) { weekStart in
            Task { await self.viewModel.moveToWeek(startingOn: weekStart) }
        }
    }

    /// 펼친 캘린더. 한 달씩 넘기고, 월 선택 시트와 같은 날짜를 고른다.
    private var monthPager: some View {
        CalendarPager(
            pages: self.viewModel.pageableMonths,
            selectedPage: self.viewModel.displayedMonth,
            pageHeight: self.monthHeight,
            content: self.monthRows
        ) { month in
            Task { await self.viewModel.selectMonth(containing: month.firstDay) }
        }
    }

    /// 한 달의 모든 주.
    private func monthRows(_ month: YearMonth) -> some View {
        VStack(spacing: Layout.weekSpacing) {
            ForEach(Array(MonthGrid(month: month).weeks.enumerated()), id: \.offset) { _, week in
                self.weekRow(week)
            }
        }
    }

    /// 한 달의 높이. 주 수만큼 늘어난다.
    private func monthHeight(_ month: YearMonth) -> CGFloat {
        let weekCount = CGFloat(MonthGrid(month: month).weeks.count)
        return weekCount * CalendarDayCell.height + (weekCount - 1) * Layout.weekSpacing
    }

    /// 한 주 7칸. 그 달이 아닌 칸은 비워 둔다.
    private func weekRow(_ week: [Date?]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                if let date {
                    CalendarDayCell(
                        number: Calendar.gregorian.component(.day, from: date),
                        day: self.viewModel.day(on: date),
                        isSelected: Calendar.gregorian.isDate(date, inSameDayAs: self.viewModel.selectedDate)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        Task { await self.viewModel.selectDate(date) }
                    }
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: Layout.blankCellHeight)
                }
            }
        }
    }
}

// MARK: - Layout

/// 홈 캘린더 카드의 Figma 값.
private enum Layout {

    static let expandedChevronRotation: Double = 180
    static let blankCellHeight: CGFloat = 1
    static let weekSpacing = Space.s8.rawValue
}
