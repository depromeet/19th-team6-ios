import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "MoongChi",
    bundleId: "com.dpm19th6team.moongchi",
    infoPlist: .extendingDefault(with: [
        "KakaoNativeAppKey": "$(KAKAO_NATIVE_APP_KEY)",
        // 카카오톡에서 로그인한 뒤 앱으로 돌아올 때 쓰는 주소다.
        "CFBundleURLTypes": [
            [
                "CFBundleTypeRole": "Editor",
                "CFBundleURLSchemes": ["kakao$(KAKAO_NATIVE_APP_KEY)"]
            ]
        ]
    ]),
    xcconfig: "Config/App.xcconfig",
    dependencies: [
        .module(.ledgerFeature),
        .module(.loginFeature),
        .module(.userDomain),
        .module(.userDataProvider),
        .module(.socialAuthProvider),
        .module(.designSystem),
        .module(.transactionDomain),
        .module(.budgetDomain),
        .module(.transactionDataProvider),
        .module(.budgetDataProvider),
        .module(.network),
        .module(.groupHomeFeature),
        .module(.shouldIBuyCreateFeature),
        .module(.shouldIBuyFeature),
        .module(.categoryFeature),
        .module(.myPageFeature),
        .module(.groupDomain),
        .module(.shouldIBuyDomain),
        .module(.groupDataProvider),
        .module(.shouldIBuyDataProvider)
    ]
)
