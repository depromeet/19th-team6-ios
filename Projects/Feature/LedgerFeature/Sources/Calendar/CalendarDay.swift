// MARK: - CalendarDay

/// 캘린더 칸 하나에 보일 하루. 오늘을 기준으로 지난 날, 오늘, 미래로 나뉘고, 미래에는 내역이 없다.
enum CalendarDay {

    /// 지난 날. 그 달 내역을 불러오기 전이면 내역이 `nil`이다.
    case past(Record?)

    /// 오늘. 이번 달 내역을 불러오기 전이면 내역이 `nil`이다.
    case today(Record?)

    /// 미래.
    case future

    /// 하루의 내역 합계와 목표 달성 여부.
    struct Record {

        /// 지출 합계(원).
        let expense: Int

        /// 수입 합계(원).
        let income: Int

        /// 하루 목표를 지켰는지. 목표를 불러오기 전이거나 정하지 않은 달이면 `nil`이다.
        let isAchieved: Bool?
    }

    /// 그날의 내역. 불러오기 전이거나 미래면 `nil`이다.
    var record: Record? {
        switch self {
        case let .past(record), let .today(record): record
        case .future: nil
        }
    }
}
