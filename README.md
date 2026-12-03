# 19th-depromeet-ios
iOS 육잡이들 

## MoongChi

iOS 18.0+ SwiftUI 앱. Xcode 프로젝트는 Tuist가 만든다.

### 실행

```bash
mise install
tuist install
tuist generate
```

- Tuist 버전은 `mise.toml`에 고정한다.
- 타깃과 빌드 설정은 Xcode에서 고치지 않고 `tuist edit`으로 매니페스트를 열어 고친 뒤 `tuist generate`를 다시 실행한다.

### 구조

```
Projects/
  App/                                메인 앱 (MoongChi)
  Domain/GreetingDomain/              모델과 프로토콜
  Data/GreetingData/                  Domain 프로토콜의 구현
  Feature/HomeFeature/                화면 + 데모 앱(Demo/)
Tuist/ProjectDescriptionHelpers/      공용 함수와 빌드 설정
Workspace.swift
```

| 프로젝트 | 의존 대상 |
| --- | --- |
| App | HomeFeature, GreetingDomain, GreetingData |
| HomeFeature | GreetingDomain |
| GreetingData | GreetingDomain |
| GreetingDomain | 없음 |

- 모듈마다 Tuist 프로젝트를 하나씩 둔다. 모듈을 추가할 때는 `Projects/<계층>/<모듈>/Project.swift`를 만들고 `Module.swift`에 case와 계층을 더한다.
- Feature는 Data를 모른다. 구현은 App이 넣어 준다.
- 데모 앱은 기능 이름의 스킴(예: `HomeFeature`)으로 실행한다.
