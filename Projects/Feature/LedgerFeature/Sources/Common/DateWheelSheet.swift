import SwiftUI

import DesignSystem
import FoundationExtension

// MARK: - DateWheelSheet

/// 연, 월, 일 휠로 날짜를 고르는 바텀시트. "선택하기"를 누를 때만 결과를 넘긴다.
/// 휠에는 최소 지원 연도 1월 1일부터 오늘까지만 나온다.
struct DateWheelSheet: View {

    /// 일 휠을 보여 줄지. 달만 고르는 화면은 `false`다.
    let showsDay: Bool

    /// "선택하기"를 눌렀을 때 고른 날짜(0시)를 받는다. 일 휠이 없으면 고른 달의 아무 날이다.
    let onSelect: (Date) -> Void

    /// 고른 날짜(0시). "선택하기" 전까지는 시트 안에서만 바뀐다.
    @State private var selection: Date

    /// 고를 수 있는 마지막 날(0시). 시트를 연 날이다.
    @State private var today = Calendar.gregorian.startOfDay(for: Date())

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// `selectedDate`(0시)를 처음 값으로 시트를 만든다. 고를 수 있는 날이어야 한다.
    init(selectedDate: Date, showsDay: Bool, onSelect: @escaping (Date) -> Void) {
        self.showsDay = showsDay
        self.onSelect = onSelect
        self._selection = State(initialValue: selectedDate)
    }

    var body: some View {
        LedgerSheet(title: "날짜 선택") {
            HStack(spacing: 0) {
                self.wheel(.year, label: "연도", unit: "년", values: self.years)
                self.wheel(.month, label: "월", unit: "월", values: self.months)

                if self.showsDay {
                    self.wheel(.day, label: "일", unit: "일", values: self.days)
                }
            }
            .frame(height: Layout.wheelHeight)

            Button("선택하기") {
                self.onSelect(self.selection)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
        }
    }

    /// 고를 수 있는 연도. 최소 지원 연도부터 올해까지다.
    private var years: ClosedRange<Int> {
        LedgerPolicy.minimumSupportedYear ... Calendar.gregorian.component(.year, from: self.today)
    }

    /// 고른 연도에서 고를 수 있는 달. 올해면 이번 달까지다.
    private var months: ClosedRange<Int> {
        let isThisYear = Calendar.gregorian.isDate(self.selection, equalTo: self.today, toGranularity: .year)

        return 1 ... (isThisYear ? Calendar.gregorian.component(.month, from: self.today) : 12)
    }

    /// 고른 달에서 고를 수 있는 날. 이번 달이면 오늘까지다.
    private var days: Range<Int> {
        let isThisMonth = Calendar.gregorian.isDate(self.selection, equalTo: self.today, toGranularity: .month)
        let daysOfMonth = Calendar.gregorian.range(of: .day, in: .month, for: self.selection) ?? 1 ..< 1

        return isThisMonth ? 1 ..< Calendar.gregorian.component(.day, from: self.today) + 1 : daysOfMonth
    }

    /// 휠 하나. 돌리면 고른 날짜의 `component`가 바뀐다.
    private func wheel(
        _ component: Calendar.Component,
        label: String,
        unit: String,
        values: some RandomAccessCollection<Int>
    ) -> some View {
        let selectedValue = Binding {
            Calendar.gregorian.component(component, from: self.selection)
        } set: { value in
            self.move(component, to: value)
        }

        return Picker(label, selection: selectedValue) {
            ForEach(values, id: \.self) { value in
                Text("\(String(value))\(unit)")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
    }

    /// 고른 날짜의 `component`를 `value`로 옮긴다. 옮긴 달에 없는 날이면 그 달 말일, 미래면 오늘이 된다.
    /// 예: 2026년 3월 31일에서 2월로 옮기면 2월 28일.
    private func move(_ component: Calendar.Component, to value: Int) {
        let difference = value - Calendar.gregorian.component(component, from: self.selection)
        guard let moved = Calendar.gregorian.date(byAdding: component, value: difference, to: self.selection) else {
            return
        }

        self.selection = min(moved, self.today)
    }
}

// MARK: - Layout

/// 날짜 선택 시트의 Figma 값.
private enum Layout {

    static let wheelHeight: CGFloat = 200
}

#Preview {
    DateWheelSheet(selectedDate: Calendar.gregorian.startOfDay(for: Date()), showsDay: true) { _ in }
}
