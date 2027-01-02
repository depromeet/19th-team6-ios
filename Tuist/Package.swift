// swift-tools-version: 6.0
import PackageDescription

/// 앱이 쓰는 외부 라이브러리 목록이다. 바꾼 뒤에는 `tuist install`로 받고 `tuist generate`를 한다.
let package = Package(
    name: "MoongChi",
    dependencies: [
        .package(url: "https://github.com/kakao/kakao-ios-sdk.git", from: "2.30.0")
    ]
)
