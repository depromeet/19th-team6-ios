import Foundation

import FeatureUtils
import FoundationExtension

// MARK: - LedgerPolicy

/// 가계부 화면들이 같이 따르는 기획 규칙.
enum LedgerPolicy {

    /// 가계부에서 볼 수 있는 가장 이른 연도. 캘린더 주 이동과 월 선택이 이 해 1월보다 앞으로 가지 않는다.
    static let minimumSupportedYear = 2024

    /// 내역 내용의 최대 글자 수.
    static let maximumContentLength = 20

    /// 내역과 목표 금액의 최댓값(원).
    static let maximumAmount = 99_999_999

    /// 최대 금액을 넘겨 입력했을 때 보여 줄 안내.
    static let maximumAmountMessage = "최대 \(AmountFormat.number(maximumAmount))원까지 입력할 수 있어요"

    /// 목표가 이 비율 이상 남으면 여유로 본다.
    static let comfortableRemainingRatio = 0.6

    /// 목표가 이 비율 이상 남으면 주의, 그보다 적게 남으면 위험으로 본다.
    static let warningRemainingRatio = 0.3

    /// 고를 수 있는 가장 이른 날. 최소 지원 연도 1월 1일 0시다.
    static let firstSupportedDay: Date = {
        guard let day = Calendar.gregorian.date(from: DateComponents(year: minimumSupportedYear, month: 1, day: 1))
        else {
            preconditionFailure("최소 지원 연도로 날짜를 만들 수 없습니다: \(minimumSupportedYear)년")
        }

        return day
    }()
}
