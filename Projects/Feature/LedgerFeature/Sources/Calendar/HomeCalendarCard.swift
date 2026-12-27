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

    /// 접힌 캘린더가 지금 보여 주는 주의 일요일. 스크롤이 멈추면 이 주로 선택 날짜를 옮긴다.
    @State private var scrolledWeekStart: Date?

    /// 접힌 캘린더가 스크롤 중인지. 스크롤 중에는 선택 주가 바뀌어도 스크롤 위치를 건드리지 않는다.
    @State private var isScrolling = false

    /// 월 선택 바텀시트를 띄웠는지.
    @State private var isMonthPickerPresented = false

    /// 월 선택 바텀시트의 내용 높이. 시트 높이를 내용에 맞추는 데 쓴다.
    @State private var monthPickerHeight: CGFloat = 0

    /// 시스템 "동작 줄이기" 설정. 켜져 있으면 캘린더가 애니메이션 없이 펼쳐지고 접힌다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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

                if self.viewModel.isExpanded {
                    ForEach(Array(self.viewModel.visibleWeeks.enumerated()), id: \.offset) { _, week in
                        self.weekRow(week)
                    }
                } else {
                    self.weekPager
                }
            }

            Button {
                withAnimation(Motion.expand.animation(reduceMotion: self.reduceMotion)) {
                    self.viewModel.toggleExpansion()
                }
            } label: {
                IconView(.chevronDown, size: .s20)
                    .foregroundStyle(.textIconTertiary)
                    .rotationEffect(.degrees(self.viewModel.isExpanded ? Constant.Layout.expandedChevronRotation : 0))
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.dsPlain)
        }
        // 날짜를 다른 곳에서 고르면(펼친 달력 등) 접힌 캘린더도 그 주를 보도록 맞춘다. 펼친 동안에도 따라가야 해서 카드에 둔다.
        .onChange(of: self.viewModel.selectedWeekStart, initial: true) { _, weekStart in
            // 앞 스크롤의 선택이 늦게 반영될 때 지금 넘기는 중인 스크롤을 되돌리지 않는다.
            if !self.isScrolling, self.scrolledWeekStart != weekStart {
                self.scrolledWeekStart = weekStart
            }
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s20)
        .padding(.bottom, .s12)
        .background(RoundedRectangle(cornerRadius: .r20).fill(.bgWt))
        .sheet(isPresented: self.$isMonthPickerPresented) {
            self.monthPicker
        }
    }

    /// 연월과 주 이동 버튼. 펼친 상태에서는 주 이동 버튼을 숨긴다.
    private var header: some View {
        HStack {
            Button {
                self.isMonthPickerPresented = true
            } label: {
                HStack(spacing: .s4) {
                    Text("\(String(self.viewModel.displayedYear)). \(self.viewModel.displayedMonth)")
                        .typography(.body1, weight: .semibold)

                    IconView(.chevronDown, size: .s20)
                }
                .foregroundStyle(.textIconPrimaryBk)
            }
            .buttonStyle(.dsPlain)

            Spacer()

            if !self.viewModel.isExpanded {
                HStack(spacing: .s16) {
                    Button {
                        self.scrollWeek(by: -1)
                    } label: {
                        IconView(.chevronLeft, size: .s24)
                            .foregroundStyle(self.viewModel
                                .canMoveToPreviousWeek ? .textIconPrimaryBk : .textIconTertiary)
                    }
                    .disabled(!self.viewModel.canMoveToPreviousWeek)

                    Button {
                        self.scrollWeek(by: 1)
                    } label: {
                        IconView(.chevronRight, size: .s24)
                            .foregroundStyle(self.viewModel.canMoveToNextWeek ? .textIconPrimaryBk : .textIconTertiary)
                    }
                    .disabled(!self.viewModel.canMoveToNextWeek)
                }
                .buttonStyle(.dsPlain)
            }
        }
    }

    /// 월 선택 바텀시트. 높이를 내용에 맞추고, 고른 달은 VM에 넘긴다.
    private var monthPicker: some View {
        MonthPickerSheet(
            selectedYear: self.viewModel.displayedYear,
            selectedMonth: self.viewModel.displayedMonth,
            currentYear: self.viewModel.currentYear,
            currentMonth: self.viewModel.currentMonth
        ) { year, month in
            Task { await self.viewModel.selectMonth(year: year, month: month) }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            self.monthPickerHeight = height
        }
        .presentationDetents([.height(self.monthPickerHeight)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(Radius.r24.rawValue)
        .presentationBackground(.bgWt)
    }

    /// 접힌 캘린더. 넘길 수 있는 주를 모두 가로로 늘어놓고 한 주씩 페이지로 넘긴다.
    /// 높이는 수입 줄이 있는 주에 맞춰 고정해, 주마다 아래 버튼이 움직이지 않게 한다.
    /// 스크롤 영역은 위아래로 넓혀 선택 링이 잘리지 않게 하고, 넓힌 만큼 바깥 간격에서 되돌린다.
    private var weekPager: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(self.viewModel.pageableWeekStarts, id: \.self) { weekStart in
                    self.weekRow(MonthGrid.week(containing: weekStart))
                        .frame(height: Constant.Layout.collapsedWeekHeight, alignment: .top)
                        .padding(.vertical, Constant.Layout.selectionRingOverflow)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .padding(.vertical, -Constant.Layout.selectionRingOverflow)
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: self.$scrolledWeekStart)
        .defaultScrollAnchor(.trailing)
        // 손이나 버튼으로 넘긴 스크롤이 멈췄을 때만 옮긴다. 페이저가 처음 나타날 때의 멈춤은 무시한다.
        .onScrollPhaseChange { oldPhase, newPhase in
            self.isScrolling = newPhase != .idle

            guard oldPhase != .idle, newPhase == .idle, let weekStart = self.scrolledWeekStart else {
                return
            }

            Task { await self.viewModel.moveToWeek(startingOn: weekStart) }
        }
    }

    /// 접힌 캘린더를 `weeks`주만큼 애니메이션으로 넘긴다. 넘길 수 있는 범위 밖이면 무시한다.
    private func scrollWeek(by weeks: Int) {
        let current = self.scrolledWeekStart ?? self.viewModel.selectedWeekStart
        guard let target = Calendar.gregorian.date(byAdding: .day, value: weeks * 7, to: current),
              self.viewModel.pageableWeekStarts.contains(target) else {
            return
        }

        withAnimation(.easeOut(duration: Constant.Animation.pageDuration)) {
            self.scrolledWeekStart = target
        }
    }

    /// 한 주 7칸. 그 달이 아닌 칸은 비워 둔다.
    private func weekRow(_ week: [Date?]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                if let date {
                    CalendarDayCell(
                        day: Calendar.gregorian.component(.day, from: date),
                        style: self.style(for: date),
                        isSelected: Calendar.gregorian.isDate(date, inSameDayAs: self.viewModel.selectedDate),
                        achievement: self.viewModel.dailyAchievement(on: date)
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
        if Calendar.gregorian.isDate(date, inSameDayAs: self.viewModel.today) {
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
        static let collapsedWeekHeight: CGFloat = 66
        static let selectionRingOverflow: CGFloat = 4
    }

    enum Animation {

        static let pageDuration: Double = 0.25
    }
}
