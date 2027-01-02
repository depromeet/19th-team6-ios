import SwiftUI

// MARK: - Icon

/// Figma 아이콘. 선·채움 아이콘은 `foregroundStyle`로 색을 바꾸고, 색 아이콘은 원래 색으로 그린다.
/// 원본은 24pt이고 `IconView`가 `IconSize` 크기로 키운다. 선 두께도 같은 배율로 커진다.
public enum Icon: String, CaseIterable, Sendable {

    /// 왼쪽 화살표. 뒤로 가기.
    case chevronLeft = "ui_chevron_left"

    /// 오른쪽 화살표. 다음 화면.
    case chevronRight = "ui_chevron_right"

    /// 아래 화살표. 펼치기.
    case chevronDown = "ui_chevron_down"

    /// 납작한 아래 화살표. 카드 펼치기.
    case chevronFlatDown = "ui_chevron_flat_down"

    /// 답글.
    case reply = "ui_reply"

    /// 닫기.
    case close = "ui_close"

    /// 살까말까 물어보기.
    case fabSalkka = "fab_salkka"

    /// 뭐살까 물어보기.
    case fabShopping = "fab_shopping"

    /// 지출 기록하기.
    case fabReceipt = "fab_receipt"

    /// 더하기.
    case plus = "ui_plus"

    /// 원 안의 더하기.
    case plusCircle = "ui_plus_circle"

    /// 더보기.
    case more = "ui_more"

    /// 작은 점 세 개. 아직 고르지 않은 항목의 동그라미 안에 둔다.
    case moreCircle = "ui_more_circle"

    /// 사람.
    case person = "ui_person"

    /// 사람 추가.
    case personAdd = "ui_person_add"

    /// 여러 사람.
    case people = "ui_people"

    /// 지갑 (흰 채움이 있어 색이 고정된다).
    case wallet = "ui_wallet"

    /// 투표 마감시간.
    case deadline = "ui_deadline"

    /// 통계.
    case reportLine = "ui_report_line"

    /// 막대 그래프. 통계.
    case stats = "ui_stats"

    /// 달력.
    case calendar = "ui_calendar"

    /// 알림.
    case bell = "ui_bell"

    /// 채팅.
    case chat = "ui_chat"

    /// 공유.
    case share = "ui_share"

    /// 편집.
    case edit = "ui_edit"

    /// 깃발.
    case flag = "ui_flag"

    /// 삭제.
    case trash = "ui_trash"

    /// 링크.
    case link = "ui_link"

    /// 바깥으로 나가는 링크. 누르면 다른 앱이나 웹으로 이동.
    case externalLink = "ui_external_link"

    /// 정보.
    case info = "ui_info"

    /// 정보 (채움).
    case infoFill = "ui_info_fill"

    /// 나누기 기호.
    case divide = "ui_divide"

    /// 등호.
    case equal = "ui_equal"

    /// 잠금.
    case lock = "ui_lock"

    /// 잠금 해제.
    case unlock = "ui_unlock"

    /// 사진.
    case image = "ui_image"

    /// 카메라.
    case camera = "ui_camera"

    /// 살까말까.
    case salkka = "ui_salkka"

    /// 설정.
    case setting = "ui_setting"

    /// 위 화살표.
    case arrowUp = "ui_arrow_up"

    /// 좋아요.
    case like = "ui_like"

    /// 싫어요.
    case dislike = "ui_dislike"

    /// 영수증.
    case receipt = "ui_receipt"

    /// 살까말까 투표.
    case salkkaThumbs = "ui_salkka_thumbs"

    /// 지갑 (채움).
    case walletFill = "ui_wallet_fill"

    /// 여러 사람 (채움).
    case peopleFill = "ui_people_fill"

    /// 사람 (채움).
    case personFill = "ui_person_fill"

    /// 원 안의 체크 (채움).
    case checkCircleFill = "ui_check_circle_fill"

    /// 원 안의 엑스 (채움).
    case closeCircleFill = "ui_close_circle_fill"

    /// 카메라 (채움).
    case cameraFill = "ui_camera_fill"

    /// 좋아요 (채움).
    case likeFill = "ui_like_fill"

    /// 싫어요 (채움).
    case dislikeFill = "ui_dislike_fill"

    /// 채팅방 만들기 (채움).
    case chatPlusFill = "ui_chat_plus_fill"

    /// 알림 (채움).
    case bellFill = "ui_bell_fill"

    /// 살까말까 투표 (채움).
    case salkkaThumbsFill = "ui_salkka_thumbs_fill"

    /// 커뮤니티 글 (채움).
    case communityFill = "ui_community_fill"

    /// 채팅 (채움).
    case chatFill = "ui_chat_fill"

    /// 차단.
    case block = "ui_block"

    /// 깃발 (채움).
    case flagFill = "ui_flag_fill"

    /// 잠금 (채움).
    case lockFill = "ui_lock_fill"

    /// 신고 (색 고정).
    case report = "color_report"

    /// 달성 체크 (색 고정).
    case achievedCheck = "color_achieved_check"

    /// 카카오 로고는 검은색으로 그린다.
    case kakao = "color_kakao"

    /// Apple 로고는 흰색으로 그린다.
    case apple = "color_apple"
}

// MARK: - CategoryIcon

/// 가계부 카테고리 아이콘. 모두 색이 고정된 아이콘이다.
/// Domain은 아이콘 식별자(`iconKey`)만 들고, 그 값을 이 타입으로 바꾸는 일은 Feature가 한다.
public enum CategoryIcon: String, CaseIterable, Sendable {

    // MARK: - 지출

    /// 식비.
    case food = "cat_food"

    /// 카페.
    case cafe = "cat_cafe"

    /// 쇼핑.
    case shopping = "cat_shopping"

    /// 교통.
    case transport = "cat_transport"

    /// 생활.
    case living = "cat_living"

    /// 문화.
    case culture = "cat_culture"

    /// 건강.
    case health = "cat_health"

    // MARK: - 수입

    /// 월급.
    case salary = "cat_salary"

    /// 용돈.
    case allowance = "cat_allowance"

    /// 부수입.
    case sideIncome = "cat_side_income"

    /// 환급.
    case refund = "cat_refund"

    // MARK: - 공통

    /// 기타.
    case etc = "cat_etc"

    // MARK: - 추가

    /// 장보기.
    case groceries = "cat_groceries"

    /// 술.
    case alcohol = "cat_alcohol"

    /// 데이트.
    case date = "cat_date"

    /// 경조사.
    case events = "cat_events"

    /// 여행.
    case travel = "cat_travel"

    /// 자동차.
    case car = "cat_car"

    /// 통신.
    case telecom = "cat_telecom"

    /// 구독.
    case subscription = "cat_subscription"

    /// 게임.
    case game = "cat_game"

    /// 도서.
    case books = "cat_books"

    /// 미용.
    case beauty = "cat_beauty"

    /// 운동.
    case exercise = "cat_exercise"

    /// 병원.
    case hospital = "cat_hospital"

    /// 교육.
    case education = "cat_education"

    /// 육아.
    case childcare = "cat_childcare"

    /// 반려동물.
    case pet = "cat_pet"

    /// 주거.
    case housing = "cat_housing"

    /// 저축.
    case savings = "cat_savings"
}

// MARK: - CategoryIcon + IconKey

public extension CategoryIcon {

    /// 서버의 카테고리 아이콘 키로 아이콘을 고른다. 키가 없거나 모르는 키면 기타 아이콘이다.
    /// 예: `food` → `.food`(`cat_food`)
    init(iconKey: String?) {
        self = iconKey.flatMap { CategoryIcon(rawValue: "cat_\($0)") } ?? .etc
    }

    /// 서버에 보낼 아이콘 키. 예: `.food` → `food`
    var iconKey: String {
        String(self.rawValue.dropFirst("cat_".count))
    }
}
