import ProjectDescription

private let bundleIdPrefix = "com.kanghun"
private let destinations: Destinations = [.iPhone, .iPad]
private let deploymentTargets: DeploymentTargets = .iOS("18.0")

/// 모든 프로젝트가 같이 쓰는 빌드 설정입니다.
private let sharedSettings: Settings = .settings(base: [
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "DEVELOPMENT_TEAM": "X4GPM9URLD",
    "ENABLE_PREVIEWS": "YES",
    "MARKETING_VERSION": "1.0",
    "SWIFT_APPROACHABLE_CONCURRENCY": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "NO"
])

/// 빌드 전에 타깃의 소스 폴더를 SwiftFormat으로 정리하는 스크립트입니다.
/// SwiftFormat 버전은 루트 `mise.toml`이 고정하고, 실행하지 못하면(미설치, 신뢰하지 않은 워크트리) 이유를 경고로 남기고 빌드를 계속합니다.
private func swiftFormatScript(sourceDirectory: String) -> TargetScript {
    .pre(
        script: """
        export PATH="$HOME/.local/share/mise/shims:/opt/homebrew/bin:/usr/local/bin:$PATH"
        # 새 워크트리는 mise.toml을 신뢰하지 않아 mise shim이 실패한다. 이유를 그대로 보여 준다.
        if ! output=$(swiftformat --version 2>&1); then
            echo "warning: SwiftFormat을 실행하지 못해 포맷을 건너뜁니다. 레포 루트에서 mise trust && mise install을 실행하세요."
            echo "$output" | sed 's/^/warning: /'
            exit 0
        fi
        swiftformat "$SRCROOT/\(sourceDirectory)"
        """,
        name: "SwiftFormat",
        basedOnDependencyAnalysis: false
    )
}

/// 메인 앱과 데모 앱 타깃의 빌드 설정입니다.
private let appSettings: SettingsDictionary = [
    "GENERATE_INFOPLIST_FILE": "YES",
    "INFOPLIST_KEY_UIApplicationSceneManifest_Generation": "YES",
    "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents": "YES",
    "INFOPLIST_KEY_UILaunchScreen_Generation": "YES",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad": "UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone": "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "INFOPLIST_KEY_UIUserInterfaceStyle": "Light",
    "SWIFT_DEFAULT_ACTOR_ISOLATION": "MainActor",
    "SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY": "YES",
    "SWIFT_VERSION": "5.0"
]

/// 메인 앱과 로그인 데모만 같은 시작 화면을 사용한다.
private let launchSettings: SettingsDictionary = appSettings.merging([
    "INFOPLIST_KEY_UILaunchScreen_Generation": "NO",
    "INFOPLIST_KEY_UILaunchStoryboardName": "LaunchScreen"
]) { _, new in new }

/// 모듈 타깃의 빌드 설정입니다. 앱과 달리 Swift 6 언어 모드로, 기본 actor 격리 없이 컴파일합니다.
private let moduleSettings: SettingsDictionary = [
    "SWIFT_DEFAULT_ACTOR_ISOLATION": "nonisolated",
    "SWIFT_VERSION": "6.0"
]

/// PhotosUI가 가져오는 Apple Network와 로컬 Swift 모듈을 구분한다.
private let networkProductName = "MoongChiNetwork"

/// 로컬 네트워크 모듈에 의존하는 모듈의 기존 import를 유지한다.
/// 두 모듈을 모두 불러오는 메인 앱은 별칭 없이 제품명을 직접 쓴다.
private func moduleBuildSettings(dependencies: [Module]) -> Settings {
    var settings = moduleSettings
    if dependencies.contains(.network) {
        settings["OTHER_SWIFT_FLAGS"] = ["$(inherited)", "-module-alias", "Network=\(networkProductName)"]
    }
    return .settings(base: settings)
}

public extension Project {

    /// 메인 앱 프로젝트를 만듭니다.
    /// `infoPlist`는 `INFOPLIST_KEY_`로 정할 수 없는 값(URL 스킴 등)이 있을 때, `xcconfig`는 git에 올리지 않을 값을 읽을 때 넘깁니다.
    static func app(
        name: String,
        bundleId: String,
        infoPlist: InfoPlist = .default,
        xcconfig: Path? = nil,
        dependencies: [TargetDependency]
    ) -> Project {
        Project(
            name: name,
            settings: sharedSettings,
            targets: [
                .target(
                    name: name,
                    destinations: destinations,
                    product: .app,
                    bundleId: bundleId,
                    deploymentTargets: deploymentTargets,
                    infoPlist: infoPlist,
                    sources: ["Sources/**/*.swift"],
                    resources: ["Resources/**"],
                    scripts: [swiftFormatScript(sourceDirectory: "Sources")],
                    dependencies: dependencies,
                    settings: .settings(
                        base: launchSettings,
                        configurations: [
                            .debug(name: .debug, xcconfig: xcconfig),
                            .release(name: .release, xcconfig: xcconfig)
                        ]
                    )
                )
            ]
        )
    }

    /// 모듈 하나의 프로젝트를 만듭니다.
    /// `hasDemo`가 `true`면 그 모듈과 의존 모듈만 연결한 데모 앱 타깃(`<모듈 이름>Demo`)을 같이 만듭니다.
    /// `demoDependencies`는 데모 앱에만 더 연결할 모듈입니다. 모듈 자신은 몰라야 하지만 데모를 띄우는 데 필요한 것(Mock이 든 DataProvider 모듈 등)을 넣습니다.
    /// `externalDependencies`는 `Tuist/Package.swift`에 적은 외부 라이브러리 중 이 모듈이 쓰는 제품의 이름입니다.
    /// `resources`를 주면 모듈 타깃에 리소스를 넣습니다. 정적 프레임워크라 Tuist가 리소스 번들을 따로 만들고, 코드에서는 `Bundle.module`로 찾습니다.
    /// `resourceSynthesizers`는 리소스 접근 코드(`<모듈>Asset` 등) 합성기입니다. 기본은 켜 두고, 끌 모듈만 `[]`를 넘깁니다.
    /// `testDependencies`를 지정한 모듈에만 단위 테스트 타깃을 추가한다.
    /// `product`는 별도 제품 형식이 필요한 모듈에만 지정한다.
    static func module(
        _ module: Module,
        product: Product = .staticFramework,
        dependencies: [Module] = [],
        externalDependencies: [String] = [],
        resources: ResourceFileElements? = nil,
        resourceSynthesizers: [ResourceSynthesizer] = .default,
        hasDemo: Bool = false,
        demoDependencies: [Module] = [],
        testDependencies: [Module]? = nil
    ) -> Project {
        let name = module.rawValue
        var targets: [Target] = [
            .target(
                name: name,
                destinations: destinations,
                product: product,
                productName: module == .network ? networkProductName : nil,
                bundleId: "\(bundleIdPrefix).MoongChi.\(name)",
                deploymentTargets: deploymentTargets,
                sources: ["Sources/**/*.swift"],
                resources: resources,
                scripts: [swiftFormatScript(sourceDirectory: "Sources")],
                dependencies: dependencies.map { .module($0) } + externalDependencies.map { .external(name: $0) },
                settings: moduleBuildSettings(dependencies: dependencies)
            )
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
                    resources: module == .loginFeature ? ["../../App/Resources/Launch/**", "../../App/Resources/Assets.xcassets"] : nil,
                    scripts: [swiftFormatScript(sourceDirectory: "Demo")],
                    dependencies: [.target(name: name)] + (dependencies + demoDependencies).map { .module($0) },
                    settings: .settings(base: module == .loginFeature ? launchSettings : appSettings)
                )
            )
        }
        if let testDependencies {
            targets.append(
                .target(
                    name: "\(name)Tests",
                    destinations: destinations,
                    product: .unitTests,
                    bundleId: "\(bundleIdPrefix).MoongChi.\(name)Tests",
                    deploymentTargets: deploymentTargets,
                    sources: ["Tests/**/*.swift"],
                    scripts: [swiftFormatScript(sourceDirectory: "Tests")],
                    dependencies: [.target(name: name)] + testDependencies.map { .module($0) },
                    settings: .settings(base: moduleSettings)
                )
            )
        }
        return Project(
            name: name,
            settings: sharedSettings,
            targets: targets,
            resourceSynthesizers: resourceSynthesizers
        )
    }
}
