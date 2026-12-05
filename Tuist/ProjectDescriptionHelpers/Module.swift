import ProjectDescription

// MARK: - Module

/// 앱을 이루는 모듈입니다.
/// 계층이 있는 모듈은 `Projects/<계층>/<모듈 이름>/`에, 계층이 없는 모듈은 `Projects/<모듈 이름>/`에 Tuist 프로젝트가 하나씩 있습니다.
public enum Module: String {

    case greetingDomain = "GreetingDomain"

    case homeFeature = "HomeFeature"

    case greetingData = "GreetingData"

    case designSystem = "DesignSystem"

    /// 모듈 프로젝트가 들어 있는 `Projects/` 아래 계층 폴더 이름입니다.
    /// 어느 계층에도 속하지 않고 `Projects/` 바로 아래 단독으로 있는 모듈은 `nil`입니다.
    var layer: String? {
        switch self {
        case .greetingDomain:
            "Domain"
        case .homeFeature:
            "Feature"
        case .greetingData:
            "Data"
        case .designSystem:
            nil
        }
    }

    var path: Path {
        if let layer = self.layer {
            .relativeToRoot("Projects/\(layer)/\(rawValue)")
        } else {
            .relativeToRoot("Projects/\(rawValue)")
        }
    }
}

public extension TargetDependency {

    /// 다른 모듈 프로젝트의 모듈 타깃에 의존합니다.
    static func module(_ module: Module) -> TargetDependency {
        .project(target: module.rawValue, path: module.path)
    }
}
