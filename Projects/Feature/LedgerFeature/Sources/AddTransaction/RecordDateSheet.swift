import SwiftUI

import DesignSystem

// MARK: - RecordDateSheet

/// 내역추가의 날짜 선택 바텀시트. 달을 넘기며 날짜를 고르고, "선택하기"를 누를 때만 결과를 넘긴다.
struct RecordDateSheet: View {

    /// 날짜 계산 기준.
    let calendar: Calendar

    /// `date`를 고를 수 있는지. 고를 수 없는 날은 회색으로 막고, 그런 날만 있는 달로는 넘기지 않는다.
    let isSelectable: (Date) -> Bool

    /// "선택하기"를 눌렀을 때 고른 날짜(0시)를 받는다.
    let onSelect: (Date) -> Void

    /// 보고 있는 달의 1일(0시).
    @State private var displayedMonth: Date

    /// 고른 날짜(0시). "선택하기" 전까지는 시트 안에서만 바뀐다.
    @State private var selection: Date

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 지금 기록할 날짜를 처음 값으로 시트를 만든다.
    init(
        selectedDate: Date,
        calendar: Calendar,
        isSelectable: @escaping (Date) -> Bool,
        onSelect: @escaping (Date) -> Void
    ) {
        self.calendar = calendar
        self.isSelectable = isSelectable
        self.onSelect = onSelect

        let selection = calendar.startOfDay(for: selectedDate)
        self._selection = State(initialValue: selection)
        self
            ._displayedMonth = State(initialValue: calendar.dateInterval(of: .month, for: selection)?
                .start ?? selection)
    }

    var body: some View {
        VStack(spacing: .s24) {
            self.titleRow
            self.monthRow
            self.monthCalendar

            Button("선택하기") {
                self.onSelect(self.selection)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }

    /// 제목과 닫기 버튼.
    private var titleRow: some View {
        HStack {
            Text("날짜 선택")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            IconButton(.close, size: .small, accessibilityLabel: "닫기") {
                self.dismiss()
            }
        }
    }

    /// 보고 있는 연월과 달 이동 버튼. 고를 수 있는 날이 없는 달로는 넘기지 않는다.
    private var monthRow: some View {
        HStack {
            Text("\(String(self.displayedYear))년 \(self.displayedMonthNumber)월")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            HStack(spacing: .s8) {
                self.monthButton(.chevronLeft, accessibilityLabel: "이전 달", offset: -1)
                self.monthButton(.chevronRight, accessibilityLabel: "다음 달", offset: 1)
            }
        }
    }

    /// 보고 있는 달의 연도.
    private var displayedYear: Int {
        self.calendar.component(.year, from: self.displayedMonth)
    }

    /// 보고 있는 달.
    private var displayedMonthNumber: Int {
        self.calendar.component(.month, from: self.displayedMonth)
    }

    /// 요일 줄과 날짜 그리드.
    private var monthCalendar: some View {
        VStack(spacing: .s8) {
            HStack(spacing: 0) {
                ForEach(MonthGrid.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .typography(.caption1, weight: .medium)
                        .foregroundStyle(.textIconTertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            VStack(spacing: .s4) {
                let weeks = MonthGrid(
                    year: self.displayedYear,
                    month: self.displayedMonthNumber,
                    calendar: self.calendar
                ).weeks
                ForEach(weeks.indices, id: \.self) { index in
                    HStack(spacing: 0) {
                        ForEach(0 ..< 7, id: \.self) { column in
                            self.dayCell(weeks[index][column])
                        }
                    }
                }
            }
        }
    }

    /// `offset`달 옮기는 버튼. 그 달에 고를 수 있는 날이 없으면 회색으로 막는다.
    private func monthButton(_ icon: Icon, accessibilityLabel: String, offset: Int) -> some View {
        let target = self.calendar.date(byAdding: .month, value: offset, to: self.displayedMonth)
        let isEnabled = target.map { self.hasSelectableDay(inMonthStartingOn: $0) } ?? false

        return Button {
            if let target {
                self.displayedMonth = target
            }
        } label: {
            IconView(icon, size: .s24)
                .foregroundStyle(isEnabled ? .textIconPrimaryBk : .textIconTertiary)
                .frame(width: Layout.monthButtonSize, height: Layout.monthButtonSize)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(accessibilityLabel)
    }

    /// `month`(1일 0시)가 있는 달에 고를 수 있는 날이 있는지. 고를 수 있는 날은 이어져 있어서 첫날과 마지막 날만 본다.
    private func hasSelectableDay(inMonthStartingOn month: Date) -> Bool {
        guard let interval = self.calendar.dateInterval(of: .month, for: month),
              let lastDay = self.calendar.date(byAdding: .day, value: -1, to: interval.end)
        else {
            return false
        }

        return self.isSelectable(interval.start) || self.isSelectable(lastDay)
    }

    /// 날짜 한 칸. 고른 날은 연초록 원, 오늘은 초록 글자, 고를 수 없는 날은 회색이다. 그 달이 아닌 칸은 비운다.
    @ViewBuilder
    private func dayCell(_ date: Date?) -> some View {
        if let date {
            let isSelected = date == self.selection
            let isSelectable = self.isSelectable(date)
            let isToday = self.calendar.isDateInToday(date)

            Button {
                self.selection = date
            } label: {
                Text("\(self.calendar.component(.day, from: date))")
                    .typography(.body3, weight: isSelected || isToday ? .semibold : .medium)
                    .foregroundStyle(
                        isSelected || (isToday && isSelectable) ? Color.brand700
                            : isSelectable ? .textIconPrimaryBk : .textIconTertiary
                    )
                    .frame(width: Layout.dateCircleSize, height: Layout.dateCircleSize)
                    .background {
                        if isSelected {
                            Circle()
                                .fill(.brand100)
                                .strokeBorder(.brand500, lineWidth: Layout.selectionLineWidth)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: Layout.dayCellHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isSelectable)
        } else {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: Layout.dayCellHeight)
        }
    }
}

// MARK: - Layout

/// 날짜 선택 시트의 Figma 값(261207 `07날짜선택`).
private enum Layout {

    static let monthButtonSize: CGFloat = 32
    static let dayCellHeight: CGFloat = 44
    static let dateCircleSize: CGFloat = 40
    static let selectionLineWidth: CGFloat = 1
}
