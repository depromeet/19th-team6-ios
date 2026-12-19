import Foundation

import FoundationExtension

// MARK: - MonthGrid

/// 한 달을 주 단위로 나눈 날짜 배치. 홈 캘린더와 날짜 선택 캘린더가 같이 쓴다.
struct MonthGrid {

    /// 요일 이름. 일요일부터 토요일까지이고, `Calendar`의 `weekday`에서 1을 뺀 값이 위치다.
    static let weekdaySymbols = ["일", "월", "화", "수", "목", "금", "토"]

    /// 주마다 일요일부터 토요일까지 7칸. 그 달이 아닌 칸은 `nil`이다.
    let weeks: [[Date?]]

    /// `year`년 `month`월의 배치를 만든다. 연월이 잘못되면 주가 하나도 없다.
    init(year: Int, month: Int, calendar: Calendar) {
        guard let interval = calendar.dateInterval(year: year, month: month),
              let numberOfDays = calendar.numberOfDays(year: year, month: month)
        else {
            self.weeks = []
            return
        }

        // 1일 앞을 그 주의 일요일까지 비우고, 날짜를 채운 뒤 마지막 주의 남은 칸을 비운다.
        let leadingBlanks = calendar.component(.weekday, from: interval.start) - 1
        let days: [Date?] = (0 ..< numberOfDays).map { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        var cells = Array(repeating: nil, count: leadingBlanks) + days
        cells += Array(repeating: nil, count: (7 - cells.count % 7) % 7)

        self.weeks = stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0 ..< $0 + 7]) }
    }

    /// `date`가 들어 있는 주의 일요일(0시). 캘린더는 기기 설정과 상관없이 일요일부터 그린다.
    static func startOfWeek(containing date: Date, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: date)
        let offset = calendar.component(.weekday, from: day) - 1

        return calendar.date(byAdding: .day, value: -offset, to: day) ?? day
    }

    /// `date`가 들어 있는 주의 일요일부터 토요일까지 7일(0시). 다른 달 날짜도 그대로 담는다.
    static func week(containing date: Date, calendar: Calendar) -> [Date] {
        let start = self.startOfWeek(containing: date, calendar: calendar)

        return (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}
