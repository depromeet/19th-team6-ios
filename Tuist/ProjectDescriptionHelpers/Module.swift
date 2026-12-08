import ProjectDescription

// MARK: - Module

/// 앱을 이루는 모듈입니다. 모듈마다 `Projects/<계층>/<모듈 이름>/`(계층이 없으면 `Projects/<모듈 이름>/`)에 Tuist 프로젝트가 하나씩 있습니다.
public enum Module: String {

    /// 가계부 화면(홈, 캘린더, 내역추가·수정 등)을 담는 기능 모듈.
    case ledgerFeature = "LedgerFeature"

    /// 지출·수입 내역과 카테고리의 모델과 규약.
    case transactionDomain = "TransactionDomain"

    /// 이달·하루 목표와 달성 판정의 모델과 규약. 내역 합계를 쓰므로 TransactionDomain에 의존한다.
    case budgetDomain = "BudgetDomain"

    /// TransactionDomain 규약의 구현.
    case transactionDataProvider = "TransactionDataProvider"

    /// BudgetDomain 규약의 구현.
    case budgetDataProvider = "BudgetDataProvider"

    /// 그룹 목록의 모델과 규약.
    case groupDomain = "GroupDomain"

    /// 살까말까 글과 투표의 모델과 규약.
    case shouldIBuyDomain = "ShouldIBuyDomain"

    /// 그룹 홈 화면을 담는 기능 모듈.
    case groupHomeFeature = "GroupHomeFeature"

    /// ShouldIBuyDomain 규약의 구현.
    case shouldIBuyDataProvider = "ShouldIBuyDataProvider"

    /// GroupDomain 규약의 구현.
    case groupDataProvider = "GroupDataProvider"

    /// 여러 기능 모듈이 같이 쓰는 색·글꼴·아이콘·공용 컴포넌트.
    case designSystem = "DesignSystem"

    /// 여러 기능 모듈이 같이 쓰는 화면용 로직(금액 형식 등). 색·글꼴·컴포넌트는 DesignSystem, 도메인 개념은 Domain에 둔다.
    case featureUtils = "FeatureUtils"

    /// 여러 모듈이 같이 쓰는 Foundation·Swift 표준 타입의 익스텐션. 그 밖의 것(도메인 개념, UI, 우리 모듈 타입의 익스텐션)은 넣지 않는다.
    case foundationExtension = "FoundationExtension"

    /// 구매 고민 투표 데이터와 등록 규약 모듈입니다.
    case shouldIBuyDomain = "ShouldIBuyDomain"

    /// 구매 고민 투표 작성 화면 모듈입니다.
    case shouldIBuyFeature = "ShouldIBuyFeature"

    /// 구매 고민 투표 저장 모듈입니다.
    case shouldIBuyDataProvider = "ShouldIBuyDataProvider"

    /// 모듈 프로젝트가 들어 있는 `Projects/` 아래 계층 폴더 이름입니다. 어느 계층에도 속하지 않는 모듈은 `nil`입니다.
    var layer: String? {
        switch self {
        case .transactionDomain, .budgetDomain, .groupDomain, .shouldIBuyDomain:
            "Domain"
        case .ledgerFeature, .groupHomeFeature, .shouldIBuyFeature:
            "Feature"
        case .transactionDataProvider, .budgetDataProvider, .shouldIBuyDataProvider, .groupDataProvider:
            "DataProvider"
        case .designSystem, .featureUtils:
            "Feature/Shared"
        case .foundationExtension:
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
