import ProjectDescription

// MARK: - Module

/// 앱을 이루는 모듈입니다. 모듈마다 `Projects/<계층>/<모듈 이름>/`(계층이 없으면 `Projects/<모듈 이름>/`)에 Tuist 프로젝트가 하나씩 있습니다.
public enum Module: String {

    /// 가계부 화면(홈, 캘린더, 내역추가·수정 등)을 담는 기능 모듈.
    case ledgerFeature = "LedgerFeature"

    /// 지출·수입 내역과 카테고리의 모델과 규약.
    case transactionDomain = "TransactionDomain"

    /// 이달·하루 목표와 달성 판정의 모델과 규약.
    case budgetDomain = "BudgetDomain"

    /// TransactionDomain 규약의 구현.
    case transactionDataProvider = "TransactionDataProvider"

    /// BudgetDomain 규약의 구현.
    case budgetDataProvider = "BudgetDataProvider"

    /// 그룹 목록의 모델과 규약.
    case groupDomain = "GroupDomain"

    /// 살까말까 글과 투표의 모델과 규약.
    case shouldIBuyDomain = "ShouldIBuyDomain"

    /// 사용자 프로필과 로그인, 회원가입, 약관 문서의 모델과 규약.
    case userDomain = "UserDomain"

    /// 스플래시, 로그인, 회원가입 화면을 담는 기능 모듈.
    case loginFeature = "LoginFeature"

    /// 그룹 홈 화면을 담는 기능 모듈.
    case groupHomeFeature = "GroupHomeFeature"
    /// 투표 작성 화면을 제공한다.
    case shouldIBuyCreateFeature = "ShouldIBuyCreateFeature"

    /// 살까말까 상세 화면을 담는 기능 모듈.
    case shouldIBuyFeature = "ShouldIBuyFeature"

    /// 여러 기능이 띄우는 카테고리 시트(추가와 수정 등)를 담는 기능 모듈.
    case categoryFeature = "CategoryFeature"

    /// 마이 탭 화면을 담는 기능 모듈.
    case myPageFeature = "MyPageFeature"

    /// ShouldIBuyDomain 규약의 구현.
    case shouldIBuyDataProvider = "ShouldIBuyDataProvider"

    /// GroupDomain 규약의 구현.
    case groupDataProvider = "GroupDataProvider"

    /// UserDomain의 로그인과 회원, 약관 문서 저장소를 구현한다.
    case userDataProvider = "UserDataProvider"

    /// UserDomain의 소셜 인증 규약의 구현. 카카오 SDK처럼 로그인에만 쓰는 외부 라이브러리는 이 모듈만 안다.
    case socialAuthProvider = "SocialAuthProvider"

    /// 여러 DataProvider가 같이 쓰는, 우리 서버의 값 형식과 앱 값 사이의 변환(날짜 문자열 등).
    /// 도메인 모델은 모른다. 서버 응답을 도메인 모델로 바꾸는 일은 각 DataProvider가 맡는다.
    case dataProviderUtils = "DataProviderUtils"

    /// 여러 기능 모듈이 같이 쓰는 색·글꼴·아이콘·공용 컴포넌트.
    case designSystem = "DesignSystem"

    /// 여러 기능 모듈이 같이 쓰는 화면용 로직(금액 형식 등). 색·글꼴·컴포넌트는 DesignSystem, 도메인 개념은 Domain에 둔다.
    case featureUtils = "FeatureUtils"

    /// 여러 모듈이 같이 쓰는 Foundation·Swift 표준 타입의 익스텐션. 그 밖의 것(도메인 개념, UI, 우리 모듈 타입의 익스텐션)은 넣지 않는다.
    case foundationExtension = "FoundationExtension"

    /// 서버 API를 부르는 통로(요청 만들기, 토큰 붙이기, 응답에서 `data` 값 꺼내기). DataProvider만 의존하고, 도메인 모델은 모른다.
    case network = "Network"

    /// 모듈 프로젝트가 들어 있는 `Projects/` 아래 계층 폴더 이름입니다. 어느 계층에도 속하지 않는 모듈은 `nil`입니다.
    var layer: String? {
        switch self {
        case .transactionDomain, .budgetDomain, .groupDomain, .shouldIBuyDomain, .userDomain:
            "Domain"
        case .loginFeature, .ledgerFeature, .groupHomeFeature, .shouldIBuyCreateFeature, .shouldIBuyFeature, .categoryFeature,
             .myPageFeature:
            "Feature"
        case .transactionDataProvider, .budgetDataProvider, .shouldIBuyDataProvider, .groupDataProvider,
             .userDataProvider, .socialAuthProvider:
            "DataProvider"
        case .designSystem, .featureUtils:
            "Feature/Shared"
        case .dataProviderUtils:
            "DataProvider/Shared"
        case .foundationExtension, .network:
            nil
        }
    }

    /// 모듈 프로젝트 폴더의 경로입니다.
    var path: Path {
        guard let layer = self.layer else {
            return .relativeToRoot("Projects/\(rawValue)")
        }
        return .relativeToRoot("Projects/\(layer)/\(rawValue)")
    }
}

public extension TargetDependency {

    /// 다른 모듈 프로젝트의 모듈 타깃에 의존합니다.
    static func module(_ module: Module) -> TargetDependency {
        .project(target: module.rawValue, path: module.path)
    }
}
