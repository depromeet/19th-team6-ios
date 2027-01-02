import DesignSystem

// MARK: - CategoryIcon + Selectable

extension CategoryIcon {

    /// 고를 수 있는 아이콘. 시안의 순서다. 추가 시트는 첫 번째 아이콘을 고른 채 시작한다.
    static let selectable: [CategoryIcon] = [
        .alcohol, .travel, .groceries, .telecom, .pet, .events,
        .beauty, .education, .subscription, .savings, .date, .exercise,
        .car, .books, .game, .hospital, .housing, .childcare,
        .food, .cafe, .shopping, .transport, .living, .culture,
        .health, .etc, .salary, .allowance, .sideIncome, .refund
    ]

    /// VoiceOver가 읽을 아이콘 이름.
    var accessibilityName: String {
        switch self {
        case .food: "식비"
        case .cafe: "카페"
        case .shopping: "쇼핑"
        case .transport: "교통"
        case .living: "생활"
        case .culture: "문화"
        case .health: "건강"
        case .salary: "월급"
        case .allowance: "용돈"
        case .sideIncome: "부수입"
        case .refund: "환급"
        case .etc: "기타"
        case .groceries: "장보기"
        case .alcohol: "술"
        case .date: "데이트"
        case .events: "경조사"
        case .travel: "여행"
        case .car: "자동차"
        case .telecom: "통신"
        case .subscription: "구독"
        case .game: "게임"
        case .books: "도서"
        case .beauty: "미용"
        case .exercise: "운동"
        case .hospital: "병원"
        case .education: "교육"
        case .childcare: "육아"
        case .pet: "반려동물"
        case .housing: "주거"
        case .savings: "저축"
        }
    }
}
