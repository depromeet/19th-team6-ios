import SwiftUI

import DesignSystem

// MARK: - MonthPickerSheet

/// 홈 캘린더의 월 선택 바텀시트. 연도를 넘기며 달을 고르고, "선택하기"를 누를 때만 결과를 넘긴다.
struct MonthPickerSheet: View {

    /// 오늘이 속한 연도. 이보다 뒤의 연도로는 넘길 수 없다.
    let currentYear: Int

    /// 오늘이 속한 달. 올해에서 이보다 뒤의 달은 고를 수 없다.
    let currentMonth: Int

    /// 시트를 열 때 선택돼 있던 연도. 처음 보여 줄 페이지를 정한다.
    private let initialYear: Int

    /// "선택하기"를 눌렀을 때 고른 연도와 달을 받는다.
    let onSelect: (_ year: Int, _ month: Int) -> Void

    /// 연도 페이저가 지금 보여 주는 연도. 스와이프하거나 연도 버튼을 누르면 바뀐다.
    @State private var scrolledYear: Int?

    /// 고른 연도와 달. "선택하기" 전까지는 시트 안에서만 바뀐다.
    @State private var selection: (year: Int, month: Int)

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 지금 선택된 연월을 처음 값으로 시트를 만든다.
    init(
        selectedYear: Int,
        selectedMonth: Int,
        currentYear: Int,
        currentMonth: Int,
        onSelect: @escaping (_ year: Int, _ month: Int) -> Void
    ) {
        self.currentYear = currentYear
        self.currentMonth = currentMonth
        self.onSelect = onSelect
        self.initialYear = selectedYear
        self._scrolledYear = State(initialValue: selectedYear)
        self._selection = State(initialValue: (selectedYear, selectedMonth))
    }

    var body: some View {
        VStack(spacing: .s24) {
            self.titleRow

            VStack(spacing: .s16) {
                self.yearRow
                self.monthPager
            }

            Button("선택하기") {
                self.onSelect(self.selection.year, self.selection.month)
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
            Text("월 선택")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            IconButton(.close, touchSize: .small, accessibilityLabel: "닫기") {
                self.dismiss()
            }
        }
    }

    /// 보고 있는 연도와 연도 이동 버튼. 최소 지원 연도와 올해에서 각각 막힌다.
    private var yearRow: some View {
        HStack {
            Text("\(String(self.displayedYear))년")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            HStack(spacing: .s8) {
                self.yearButton(
                    .chevronLeft,
                    accessibilityLabel: "이전 연도",
                    isEnabled: self.displayedYear > LedgerPolicy.minimumSupportedYear
                ) {
                    self.scrollYear(by: -1)
                }

                self.yearButton(
                    .chevronRight,
                    accessibilityLabel: "다음 연도",
                    isEnabled: self.displayedYear < self.currentYear
                ) {
                    self.scrollYear(by: 1)
                }
            }
        }
    }

    /// 지금 보고 있는 연도. 페이저가 자리를 잡기 전에는 처음 고른 연도다.
    private var displayedYear: Int {
        self.scrolledYear ?? self.selection.year
    }

    /// 넘겨 볼 수 있는 연도. 최소 지원 연도부터 올해까지.
    private var pageableYears: [Int] {
        Array(LedgerPolicy.minimumSupportedYear ... self.currentYear)
    }

    /// 연도마다 월 그리드를 가로로 늘어놓고 한 해씩 페이지로 넘긴다.
    private var monthPager: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(self.pageableYears, id: \.self) { year in
                    self.monthGrid(year)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: self.$scrolledYear)
        .defaultScrollAnchor(self.initialScrollAnchor)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// 시트를 열 때 고른 연도의 페이지가 보이도록 하는 스크롤 기준점. 페이지 폭이 같아서 몇 번째 페이지인지의 비율이 곧 기준점이다.
    private var initialScrollAnchor: UnitPoint {
        let years = self.pageableYears
        guard years.count > 1, let index = years.firstIndex(of: self.initialYear) else {
            return .leading
        }

        return UnitPoint(x: CGFloat(index) / CGFloat(years.count - 1), y: 0)
    }

    /// 연도 페이저를 `years`해만큼 애니메이션으로 넘긴다. 넘길 수 있는 범위 밖이면 무시한다.
    private func scrollYear(by years: Int) {
        let target = self.displayedYear + years
        guard self.pageableYears.contains(target) else {
            return
        }

        withAnimation(.easeOut(duration: Constant.Animation.pageDuration)) {
            self.scrolledYear = target
        }
    }

    /// `year`년의 1월부터 12월까지 3열 그리드.
    private func monthGrid(_ year: Int) -> some View {
        Grid(horizontalSpacing: Space.s8.rawValue, verticalSpacing: Space.s8.rawValue) {
            ForEach(0 ..< 4, id: \.self) { row in
                GridRow {
                    ForEach(1 ... 3, id: \.self) { column in
                        self.monthCell(year: year, month: row * 3 + column)
                    }
                }
            }
        }
    }

    /// 연도 이동 버튼. 넘길 수 없으면 회색으로 막는다.
    private func yearButton(_ icon: Icon, accessibilityLabel: String, isEnabled: Bool,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            IconView(icon, size: .s24)
                .foregroundStyle(isEnabled ? .textIconPrimaryBk : .textIconTertiary)
                .frame(width: Constant.Layout.yearButtonSize, height: Constant.Layout.yearButtonSize)
                .contentShape(Circle())
        }
        .buttonStyle(.dsPlain)
        .disabled(!isEnabled)
        .accessibilityLabel(accessibilityLabel)
    }

    /// 달 하나. 고른 달은 연초록 배경, 미래 달은 회색으로 막는다.
    private func monthCell(year: Int, month: Int) -> some View {
        let isSelected = self.selection == (year, month)
        let isFuture = (year, month) > (self.currentYear, self.currentMonth)

        return Button {
            self.selection = (year, month)
        } label: {
            Text("\(month)월")
                .typography(.body3, weight: isSelected ? .semibold : .medium)
                .foregroundStyle(isSelected ? .brand700 : isFuture ? .textIconTertiary : .textIconPrimaryBk)
                .frame(maxWidth: .infinity)
                .frame(height: Constant.Layout.monthCellHeight)
                .background(Capsule().fill(isSelected ? Color.brand100 : .clear))
                .contentShape(Capsule())
        }
        .buttonStyle(.dsPlain)
        .disabled(isFuture)
    }
}

// MARK: - Constant

/// 월 선택 바텀시트의 Figma 값.
private enum Constant {

    enum Layout {

        static let yearButtonSize: CGFloat = 32
        static let monthCellHeight: CGFloat = 48
    }

    enum Animation {

        static let pageDuration: Double = 0.25
    }
}

#Preview {
    MonthPickerSheet(selectedYear: 2026, selectedMonth: 11, currentYear: 2026, currentMonth: 12) { _, _ in }
}
