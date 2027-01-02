import ProjectDescription
import ProjectDescriptionHelpers

/// Alamofire가 가져오는 Apple Network와 충돌하지 않도록 로컬 network 모듈에 의존하지 않는다.
let project = Project.module(
    .socialAuthProvider,
    dependencies: [.userDomain],
    externalDependencies: ["KakaoSDKAuth", "KakaoSDKCommon", "KakaoSDKUser"]
)
