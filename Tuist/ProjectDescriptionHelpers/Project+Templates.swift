import ProjectDescription

private let bundleIdPrefix = "com.kanghun"
private let destinations: Destinations = [.iPhone, .iPad]
private let deploymentTargets: DeploymentTargets = .iOS("18.0")

/// 모든 프로젝트가 같이 쓰는 빌드 설정입니다.
private let sharedSettings: Settings = .settings(base: [
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "DEVELOPMENT_TEAM": "W35T2QAC67",
    "ENABLE_PREVIEWS": "YES",
    "MARKETING_VERSION": "1.0",
    "SWIFT_APPROACHABLE_CONCURRENCY": "YES",
])

/// 메인 앱과 데모 앱 타깃의 빌드 설정입니다.
private let appSettings: SettingsDictionary = [
    "GENERATE_INFOPLIST_FILE": "YES",
    "INFOPLIST_KEY_UIApplicationSceneManifest_Generation": "YES",
    "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents": "YES",
    "INFOPLIST_KEY_UILaunchScreen_Generation": "YES",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad": "UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone": "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "SWIFT_DEFAULT_ACTOR_ISOLATION": "MainActor",
    "SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY": "YES",
    "SWIFT_VERSION": "5.0",
]

/// 모듈 타깃의 빌드 설정입니다. 앱과 달리 Swift 6 언어 모드로, 기본 actor 격리 없이 컴파일합니다.
private let moduleSettings: SettingsDictionary = [
    "SWIFT_DEFAULT_ACTOR_ISOLATION": "nonisolated",
    "SWIFT_VERSION": "6.0",
]

extension Project {
    /// 메인 앱 프로젝트를 만듭니다.
    public static func app(name: String, dependencies: [TargetDependency]) -> Project {
        Project(
            name: name,
            settings: sharedSettings,
            targets: [
                .target(
                    name: name,
                    destinations: destinations,
                    product: .app,
                    bundleId: "\(bundleIdPrefix).\(name)",
                    deploymentTargets: deploymentTargets,
                    sources: ["Sources/**/*.swift"],
                    resources: ["Resources/**"],
                    dependencies: dependencies,
                    settings: .settings(base: appSettings)
                ),
            ]
        )
    }

    /// 모듈 하나의 프로젝트를 만듭니다.
    /// `hasDemo`가 `true`면 그 모듈과 의존 모듈만 연결한 데모 앱 타깃(`<모듈 이름>Demo`)을 같이 만듭니다.
    public static func module(
        _ module: Module,
        dependencies: [Module] = [],
        hasDemo: Bool = false
    ) -> Project {
        let name = module.rawValue
        var targets: [Target] = [
            .target(
                name: name,
                destinations: destinations,
                product: .staticFramework,
                bundleId: "\(bundleIdPrefix).MoongChi.\(name)",
                deploymentTargets: deploymentTargets,
                sources: ["Sources/**/*.swift"],
                dependencies: dependencies.map { .module($0) },
                settings: .settings(base: moduleSettings)
            ),
        ]
        if hasDemo {
            targets.append(
                .target(
                    name: "\(name)Demo",
                    destinations: destinations,
                    product: .app,
                    bundleId: "\(bundleIdPrefix).MoongChi.\(name)Demo",
                    deploymentTargets: deploymentTargets,
                    sources: ["Demo/**/*.swift"],
                    dependencies: [.target(name: name)] + dependencies.map { .module($0) },
                    settings: .settings(base: appSettings)
                )
            )
        }
        return Project(name: name, settings: sharedSettings, targets: targets)
    }
}
