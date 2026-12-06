import Foundation

// MARK: - Calendar + Month

public extension Calendar {

    /// `year`년 `month`월의 일수. 연월이 잘못되면 `nil`.
    func numberOfDays(year: Int, month: Int) -> Int? {
        guard let interval = self.dateInterval(year: year, month: month) else {
            return nil
        }

        return self.range(of: .day, in: .month, for: interval.start)?.count
    }

    /// `year`년 `month`월 1일 0시부터 다음 달 1일 0시 직전까지의 기간.
    /// 연월로 날짜를 만들 수 없거나, 13월처럼 범위를 벗어나 다른 연월로 넘어가면 `nil`.
    func dateInterval(year: Int, month: Int) -> DateInterval? {
        guard let firstDay = self.date(from: DateComponents(year: year, month: month, day: 1)),
              self.component(.year, from: firstDay) == year,
              self.component(.month, from: firstDay) == month else {
            return nil
        }

        return self.dateInterval(of: .month, for: firstDay)
    }
}
