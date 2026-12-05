import ProjectDescription

// MARK: - Module

/// 앱을 이루는 모듈입니다. 모듈마다 `Projects/<계층>/<모듈 이름>/`에 Tuist 프로젝트가 하나씩 있습니다.
public enum Module: String {

    case greetingDomain = "GreetingDomain"

    case homeFeature = "HomeFeature"

    case greetingData = "GreetingData"

    case designSystem = "DesignSystem"

    /// 모듈 프로젝트가 들어 있는 `Projects/` 아래 폴더 이름입니다.
    var layer: String {
        switch self {
        case .greetingDomain:
            "Domain"
        case .homeFeature:
            "Feature"
        case .greetingData:
            "Data"
        case .designSystem:
            "Feature/Shared"
        }
    }

    var path: Path {
        .relativeToRoot("Projects/\(self.layer)/\(rawValue)")
    }
}

public extension TargetDependency {

    /// 다른 모듈 프로젝트의 모듈 타깃에 의존합니다.
    static func module(_ module: Module) -> TargetDependency {
        .project(target: module.rawValue, path: module.path)
    }
}
