import Foundation

import FoundationExtension

// MARK: - YearMonth

/// 연도와 달의 묶음. 홈 ViewModel이 어느 달을 불러왔는지 구분하는 데 쓴다.
struct YearMonth: Hashable {

    /// 서기 연도.
    let year: Int

    /// 달(1~12).
    let month: Int

    /// `date`가 속한 연월을 만든다.
    /// 예: 2026년 12월 18일 → 2026년 12월
    init(containing date: Date) {
        self.year = Calendar.gregorian.component(.year, from: date)
        self.month = Calendar.gregorian.component(.month, from: date)
    }

    /// 그 달 1일 0시. 연월로 날짜를 만들 수 없으면 `nil`.
    var firstDay: Date? {
        Calendar.gregorian.dateInterval(year: self.year, month: self.month)?.start
    }
}
