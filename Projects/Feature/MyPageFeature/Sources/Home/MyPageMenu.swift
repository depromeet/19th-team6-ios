import DesignSystem

// MARK: - MyPageMenu

/// 마이 홈의 메뉴 한 줄이 가리키는 것.
enum MyPageMenu {

    /// 자주 쓰는 내역 관리.
    case favorites

    /// 내역을 나누는 카테고리 관리.
    case categories

    /// 내가 올린 살까말까와 뭐살까.
    case myConcerns

    /// 내가 투표하거나 댓글을 단 고민.
    case participatedConcerns

    /// 커뮤니티에서 내가 한 활동.
    case myCommunity

    /// 커뮤니티에서 차단한 유저 관리.
    case blockedUsers

    /// 알림을 종류별로 켜고 끄기.
    case notificationSettings

    /// 공지사항.
    case notices

    /// 의견 보내기.
    case feedback

    /// 약관 및 개인정보 처리방침.
    case terms

    /// 지금 앱의 버전.
    case appVersion

    /// 로그아웃.
    case logout

    /// 회원 탈퇴.
    case withdrawal

    /// 줄에 보이는 이름.
    var title: String {
        switch self {
        case .favorites: "내 즐겨찾기"
        case .categories: "내 카테고리"
        case .myConcerns: "내 고민 기록"
        case .participatedConcerns: "참여한 고민"
        case .myCommunity: "내 커뮤니티"
        case .blockedUsers: "차단한 유저"
        case .notificationSettings: "알림 설정"
        case .notices: "공지사항"
        case .feedback: "의견 보내기"
        case .terms: "약관 및 개인정보 처리방침"
        case .appVersion: "앱 버전"
        case .logout: "로그아웃"
        case .withdrawal: "탈퇴하기"
        }
    }

    /// 이름 앞의 아이콘. 로그아웃과 탈퇴하기는 아이콘이 없어 `nil`이다.
    var icon: Icon? {
        switch self {
        case .favorites, .myConcerns: .salkkaThumbsFill
        case .categories, .myCommunity: .communityFill
        case .participatedConcerns, .feedback: .chatFill
        case .blockedUsers: .block
        case .notificationSettings: .bellFill
        case .notices: .flagFill
        case .terms: .lockFill
        case .appVersion: .infoFill
        case .logout, .withdrawal: nil
        }
    }
}

// MARK: - MyPageMenu.Section

extension MyPageMenu {

    /// 카드 하나로 묶어 보여 주는 메뉴 묶음. 선언한 순서대로 위에서부터 보인다.
    enum Section: CaseIterable {

        /// 가계부 관리.
        case ledger

        /// 고민.
        case concern

        /// 커뮤니티.
        case community

        /// 고객지원 및 앱.
        case support

        /// 로그아웃과 탈퇴.
        case account

        /// 카드 위쪽의 제목. 계정 묶음은 제목이 없어 `nil`이다.
        var title: String? {
            switch self {
            case .ledger: "가계부 관리"
            case .concern: "고민"
            case .community: "커뮤니티"
            case .support: "고객지원 및 앱"
            case .account: nil
            }
        }

        /// 묶음에 든 메뉴. 위에서부터 보이는 순서다.
        var menus: [MyPageMenu] {
            switch self {
            case .ledger: [.favorites, .categories]
            case .concern: [.myConcerns, .participatedConcerns]
            case .community: [.myCommunity, .blockedUsers]
            case .support: [.notificationSettings, .notices, .feedback, .terms, .appVersion]
            case .account: [.logout, .withdrawal]
            }
        }
    }
}
