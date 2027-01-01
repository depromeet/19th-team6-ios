문제가 생기면 예외를 더하기 전에, 그 문제를 낳은 구조나 기존 규칙이 잘못됐는지 먼저 본다. 거기가 맞을 때만 예외를 둔다. 코드와 이 문서 모두 같다.

# 참고 문서

- 피그마 디자인 요약: [.decisions/figma-design.md](.decisions/figma-design.md). 화면과 기획 규칙은 피그마보다 이 문서를 먼저 본다. 어느 피그마 스냅샷 기준인지는 문서 맨 위 날짜를 본다. 디자인이 바뀌면 같이 고친다.
- API 명세: [Swagger](https://sago-moongchi.com/swagger-ui/index.html). API를 연동할 때마다 이 문서의 엔드포인트와 요청/응답 스키마를 기준으로 맞춘다. 코드나 다른 문서와 다르면 Swagger를 따른다.
- 브랜치별 결정 기록: `.decisions/<브랜치 슬러그>.md`. 슬러그는 브랜치 이름의 `/`를 `__`로, 영문, 숫자, `.`, `_`, `-`가 아닌 문자를 `-`로 바꾼 것이다. 예: `feat/#31-domain-modeling`이면 `feat__-31-domain-modeling.md`.
- `MVP-`로 시작하는 브랜치: 바이브코딩으로 만든 시제품이다. 화면이 어떻게 동작하는지만 참고하고, 모델, 구조, 구현 방식은 따르지 않는다.

# 구조 (지향)

지금 코드가 이 틀을 따르고, 앞으로도 이 방향으로 맞춘다. 모듈 이름이나 개수는 바뀌어도 이 틀은 유지한다.

| 계층 | 맡는 것 |
| --- | --- |
| App | 조립. 어떤 구현을 쓸지 골라 화면에 넣는다 |
| Feature | 화면과 ViewModel. 화면 상태와 화면 규칙 |
| Domain | 모델, Repository 프로토콜, UseCase. 도메인 규칙과 데이터 조합 |
| DataProvider | Repository 구현. 가져오기, 저장, 캐시 |
| 공용 | 여러 기능이 같이 쓰는 UI와 화면용 로직, 표준 타입 익스텐션 |

- 의존은 App → Feature → Domain ← DataProvider 한 방향이다. Feature는 구현을 모르고, 구현을 갈아 끼워도 Feature는 바뀌지 않는다.
- 도메인은 개념별로 나누고, 쓰는 쪽이 필요 없는 걸 끌고 오지 않게 한다. 도메인끼리는 한 방향으로만 안다.
- 기능마다 데모 앱으로 따로 띄울 수 있게 한다. 데모는 Mock 구현과 샘플 데이터를 쓴다.
- 어디에 둘지 헷갈리면: 화면 디자인이 통째로 바뀌어도 그대로인 코드는 Domain, 같이 바뀌는 코드는 Feature.

## 구조를 보는 법

여기서는 구조를 본다. 맞게 동작하는지는 이것과 따로 확인한다. 설계할 때, 코드를 다 짠 뒤, 리뷰할 때 모두 이 순서로 본다.

1. 바뀐 타입을 하나도 빼지 않고 적는다. 아래 계층부터 본다: 의존 설정 → Domain → DataProvider → ViewModel → View → App 조립.
2. 타입과 메서드마다 세 가지를 적는다.
   - **무엇을 알고 있나.** 들고 있는 값, 만들거나 부르는 다른 타입, import하는 모듈이 모두 아는 것이다.
   - **이름대로 하고 있나.** 이름만 보고 떠오르는 일과 실제로 하는 일을 나란히 적는다. 둘이 다르면 이름이나 역할 중 하나가 틀린 거다. 예: `refreshSummaries()`는 다시 받아 온다는 이름인데 첫 목록도 이걸로 받았다. 그래서 `loadSummaries()`로 바꿨다. `ShouldIBuyPollProducts`는 상품 묶음처럼 들리는데 실제로는 투표 종류였다. 지금은 `Vote.Kind`다.
   - **다른 데서도 쓸 수 있나.** 다른 화면에서 쓴다고 치고 부르는 코드를 한 줄 적어 본다. 그 줄이 어색하면 이상한 거다.
3. 다 적은 다음에 판단한다. 이상하면 보통 셋 중 하나다.
   - **몰라도 되는 걸 안다.** `Transaction`이 어느 그룹에 공유됐는지 알거나, DesignSystem이 사지마는 빨간색이라는 걸 아는 경우다. 알아야 하는 쪽으로 옮긴다. 한 곳에만 필요한 걸 공용이 아는 것도 같다. 리소스 접근 코드는 DesignSystem에서만 끄면 되는데, 공용 템플릿에서 꺼서 모든 모듈이 꺼졌다. 공용은 기본값을 두고, 필요한 쪽만 다른 값을 넘긴다.
   - **같은 걸 둘이 안다.** 같은 값이 두 군데 있거나, 한 값을 정하면 다른 값도 정해지는 경우다. 읽어서는 잘 안 보이니, 타입이 들고 있는 값을 둘씩 짝지어 실제 값을 넣어 본다. 만들 수는 있는데 실제로는 없는 조합이 나오면, 그 조합을 만들 수 없게 합친다. 예: 불러오는 중인지, 실패했는지, 받은 값을 따로 두지 않고 `LoadState` 하나에 담는다.
   - **없어도 되는 게 있다.** 이미 있는 모델의 일부만 담거나, 모델 둘을 묶기만 한 타입이 그렇다. 있는 모델로 되면 지운다. 예: 내역에 카테고리를 붙여 보여 주려고 `CategorizedTransaction`을 따로 뒀는데, 서버가 내역에 카테고리를 담아 줘서 `Transaction`이 `category`를 직접 들게 하고 지웠다. 담는 값이 실제로 다르면 나눈다. `TransactionSubmission`은 저장하기 전이라 `id`가 없어서 `Transaction`과 따로 둔다.
4. 이대로 두면 나중에 구조를 다시 짜야 하는 것을 맨 위에 쓴다. 여러 개가 같은 원인에서 나왔으면 원인 하나로 말한다. 나머지도 버리지 말고 아래에 한 줄씩 적는다.

"서버가 이렇게 줘서"는 이유가 안 된다. DataProvider에서 바꿔 담고, 그래도 이상하면 서버에 바꿀 수 있는지 물어본다.

# 데이터 방침 (서버에 연결하지 않은 기능)

아직 서버에 연결하지 않은 기능은 App에서도 Mock 데이터로 만든다. 서버에 연결한 기능은 App이 Remote 구현을 쓰고, Mock 구현은 데모용으로 남긴다. 모든 기능을 서버에 연결하면 이 섹션을 지운다.

- '작동하는 것처럼' 만든다. 예를 들어 살까말까에 투표하면 득표 수와 내 선택이 화면에 바로 반영돼야 한다.
- Mock 구현은 DataProvider 모듈에 둔다. 샘플 데이터도 그 모듈이 들고, 인자 없는 `init()`으로 샘플을 든 채 시작한다. 데모와 App이 같은 샘플을 쓰게 하기 위해서다. 나중에 네트워크 구현으로 갈아 끼울 때 Feature 코드가 바뀌지 않아야 한다.
- Mock 구현은 App이 하나만 만들어 여러 화면에 같이 넣는다. 화면마다 따로 만들면 한 화면에서 바꾼 게 다른 화면에 안 보인다.

# 프로젝트 컨벤션

## 브랜치

`<타입>/#<이슈 번호>-<작업 내용>` 형태로 만든다. 작업 내용은 영어 소문자, 단어는 `-`로 잇는다.

```
feat/#3-something-happened
```

## 커밋

### 단위

- 커밋 하나에 변경 이유 하나. 모듈이 아니라 "왜 바꿨나"로 나눈다. 다만 코드 리뷰 반영에서 마이너한 수정(이름, 오타, 접근 제어자 등)은 한 커밋으로 묶어도 된다.
- 커밋마다 빌드가 되도록 아래 계층부터 쌓는다: 도메인 → 피쳐 로직 → UI → 연결.
- `Project.swift`의 의존 추가는 그 의존을 처음 쓰는 커밋에 같이 넣는다. 모듈을 새로 만들 때만 따로 뗀다.
- 푸시 전에 앞 커밋의 내용을 고치면 새 커밋으로 쌓지 않고 그 커밋에 합친다(fixup). 커밋마다 최종 모양을 유지한다.
- 푸시 후, 특히 PR을 올린 뒤에는 합치지 않고 새 커밋으로 쌓는다.

### 타입

| 타입 | 언제 |
| --- | --- |
| `[feat]` | 새로운 기능 구현 |
| `[fix]` | 버그, 오류 해결 |
| `[chore]` | 코드 수정, 내부 파일 수정, 애매한 것들이나 잡일, 에셋 추가, 쓸모없는 코드 삭제 등 |
| `[docs]` | README나 WIKI 등의 문서 개정 |
| `[refactor]` | 전면 수정이 있을 때 |
| `[setting]` | 라이브러리 추가, 프로젝트 설정 관련 |

### 메시지

```
[<타입>] #<이슈 번호> <작업 내용>

- (선택) 필요하면 리스트 형태로 추가 설명
```

- 소문자로 작성한다.
- 한글로 작성한다.
- 제목은 명령문 형태로, 50자 이내로 작성한다.

```
[feat] #1 로그인 화면 UI 구현
[chore] #3 온보딩 이미지 에셋 추가
[fix] #5 캘린더 날짜 선택 오류 수정
```

## 코드 스타일

포맷(줄 바꿈, `self.`, 타입과 extension의 `MARK`, 파일 헤더 삭제 등)은 빌드할 때 SwiftFormat이 맞춘다. 직접 맞추지 말고, 아래처럼 SwiftFormat이 못 잡는 것만 지킨다.

### 파일 구성

- import는 시스템 프레임워크, 빈 줄, 프로젝트 모듈 순서로 둔다. 각 묶음 안은 알파벳 순이다.
- 저장 프로퍼티와 init은 타입 본문에 두고, 기능 묶음은 `// MARK: - 묶음 이름` extension으로 나눈다. 예: `LedgerHomeViewModel`의 공통, 캘린더, 일일 내역.
- 프로토콜 구현은 `// MARK: - 프로토콜 이름` extension에 모은다. 구현할 멤버가 없는 채택(`Sendable`, `Equatable`, `Identifiable`, `CaseIterable`)은 선언에 바로 붙인다.
- `Codable` 같은 채택은 실제로 쓰는 곳이 생길 때 붙인다.
- 모듈 밖에서 쓰지 않는 타입은 `public`을 붙이지 않는다.
- `guard`의 `else` 본문은 다음 줄에 두고, `guard` 블록 뒤에는 빈 줄을 둔다.
- 인스턴스가 필요 없는 함수와 상수 묶음은 case 없는 `enum`에 둔다. 예: `AmountFormat`. 기능의 기획 규칙 값은 `LedgerPolicy`처럼 `<기능>Policy`에 모은다.

### 주석

- 타입, 프로퍼티, 메서드마다 `///` 문서 주석을 단다. 문장은 "~다"로 끝낸다.
- 타입 이름을 옮기지 말고 무엇을 담는지, 언제 `nil`인지, 누가 부르는지를 쓴다. "식별자.", "제목." 대신 "선택 날짜의 내역. 불러오기 전이면 빈 배열이다."처럼 쓴다.
- 값을 바꾸는 함수는 예시를 붙인다. 예: "`300000` → `+30만`".
- 다른 모듈이 쓰는 API(DesignSystem 컴포넌트, FoundationExtension)는 문서 주석에 ```` ```swift ```` 사용 예시를 넣는다.
- 미룬 일은 `// TODO:`로 무엇을 언제 할지 남긴다.

### 이름

- ViewModel 메서드는 View가 아니라 ViewModel이 하는 일로 짓는다. `load()`, `selectTab(_:)`, `publish()`처럼 쓰고, `viewDidLoad()`나 `uploadButtonTapped()`처럼 짓지 않는다. 언제 부를지는 View가 정한다.
- 주입받는 UseCase 변수에는 `UseCase` 접미사를 붙인다. 예: `loadMonthlyTransactionsUseCase.execute(in:)`. 부르는 곳에서 UseCase를 쓴다는 게 바로 보이게 하기 위해서다.
- 타입 안 프로퍼티에 타입 이름을 반복하지 않는다. `poll.pollTitle`이 아니라 `poll.title`로 쓴다.
- 이름이 담은 값을 정확히 가리키게 한다. 득표 수만 담으면 `VoteTally`, 내 선택까지 담으면 `VoteStatus`로 짓는다. 작성 중인 글과 올라간 글처럼 단계가 다르면 `Draft`, `Post`로 나눈다.
- 새로 만드는 값의 타입은 이렇게 이름 짓는다. 화면에서 입력 중인 값은 `…Draft`(Feature), 저장해 달라고 넘기는 값은 `…Submission`(Domain), 서버로 보내는 바디는 `…Request`(DataProvider)다.
- 무엇을 담는지 알 수 없는 `String` 인자에는 인자 레이블을 붙인다.

### Domain

- UseCase는 프로토콜과 `struct XxxUseCaseImpl`로 나누고, 메서드는 `execute`로 둔다. 프로토콜은 `Sendable`을 채택한다.
- Repository 프로토콜에는 데이터를 읽고 바꾸는 동작만 둔다. 서버가 해 주는 동작(`vote`, `cancelVote`)과, Combine을 쓰면 구독과 불러오기(`transactionsPublisher`, `loadIfNeeded`)다. 어떤 상황에 무엇을 부를지는 UseCase가 `switch`로 정한다.
- 도메인에 화면 정책을 넣지 않는다. 좌우 위치, 화면 문구, 입력 제한(글자 수, 최대 금액)은 화면이 정하고, 도메인은 `buy`, `notBuy`처럼 뜻만 담는다. 도메인은 DesignSystem을 import하지 않는다.
- 어느 화면에서 와도 안 되는 값(음수 가격, 열 수 없는 링크)은 UseCase가 막는다. 글자 수처럼 화면을 위한 제한과 다르다.
- 다른 모델의 값을 화면에 같이 보여 주면 통째로 담고, 가리키기만 하면 ID만 쓴다. 이름으로 가리키지 않고, ID 타입은 `ShouldIBuy.ID`처럼 그 모델의 것을 쓴다. 보여 줄 값인데 ID만 담으면, 서버가 준 값을 버리고 API를 한 번 더 불러야 한다. 예를 들어 댓글에서
  - 작성자는 통째로 담는다(`author: UserProfile`). 댓글마다 닉네임과 사진이 보인다.
  - 작성자가 투표한 상품은 ID만 쓴다(`Vote.Choice.product(Product.ID)`). 어느 상품인지만 알면 된다.
  - 통째로 담은 값은 불러온 시점의 값이다. 최신 값이 필요하면 다시 조회한다.
- 화면 문구를 구분하는 값으로 쓰지 않는다. `"A"` 같은 라벨 대신 enum이나 ID를 쓴다. 문구를 바꾸면 다른 것을 가리키게 된다.
- 값을 바꾸는 길은 하나로 둔다. `public var` 대신 `private(set)`과 메서드를 쓰거나, 전부 `let`으로 두고 새 값으로 통째로 바꾼다.
- 글마다 달라지는 부분은 데이터로 표현하고, 모든 글에 공통인 규칙은 한 곳에서 처리한다. 예: 선택지는 `.choice([Product])`에 담고, `products[0]`이 A라고 약속하지 않고 개수만큼 그린다.

### DataProvider

Combine은 한 화면에서 바꾼 값이 다른 화면에도 바로 보여야 할 때만 쓴다. 조회만 하는 값(예: 카테고리)은 쓰지 않는다.

| | Combine을 안 쓸 때 | Combine을 쓸 때 |
| --- | --- | --- |
| Repository 구현 | `Remote…Repository`, `Mock…Repository` | `Publishing…Repository` 하나 |
| 가져오고 저장하기 | 위의 구현이 같이 한다 | `Remote…DataSource`, `Mock…DataSource` |

Combine을 쓸 때는 이렇게 만든다. 예: `PublishingTransactionRepository`, `TransactionDataSource`.

- `Publishing…Repository`가 받은 값을 들고 있다가, 바뀌면 내보낸다. 언제 무엇을 내보낼지는 여기에만 쓴다. Remote와 Mock에 쓰면 둘이 다르게 동작할 수 있다.
- `…DataSource`는 가져오고 저장한 결과를 돌려주기만 한다. 프로토콜도 DataProvider 모듈에 둬서, UseCase가 내보내기를 건너뛰고 부를 수 없게 한다.
- 아직 안 받은 값은 내보내지 않는다. 빈 배열을 내보내면 화면이 "내역 없음"으로 안다.
- 실패하면 내보내지 않고 에러를 던진다.
- App이 하나만 만들어 여러 화면에 같이 넣는다.
- UseCase는 구독하는 `Observe…UseCase`와 받아 오게 하는 `Load…UseCase`로 나눈다. ViewModel은 구독으로 받은 값을 화면에 보여 준다.

### ViewModel

- `@MainActor @Observable public final class`로 만든다. 화면이 읽는 상태는 `private(set) var`, 주입받은 의존성은 `@ObservationIgnored private let`으로 둔다.
- init에서 요청을 보내지 않는다. View의 `.task`에서 `loadIfNeeded()`를 부르고, 중복 조회는 ViewModel이 막는다.
- 서로 기다릴 필요 없는 조회는 `async let`으로 동시에 보낸다.
- 이미 받았거나 받는 중인 데이터는 다시 조회하지 않는다. 예: `LedgerHomeViewModel.fetchTransactionsIfNeeded(in:)`.
- 검색어처럼 조건이 바뀌어 응답이 겹칠 수 있는 조회는 요청 번호를 매겨 늦게 도착한 이전 응답을 버린다.
- 서로 다른 데이터의 조회를 `try` 하나로 묶지 않는다. 하나가 실패해도 나머지는 보여야 한다. 지금 처리하지 않을 거면 TODO를 남긴다.
- 사용자가 누른 동작은 화면에 먼저 반영하고, 실패하면 보관해 둔 이전 값으로 되돌린다.
- 이미지 변환처럼 무거운 일은 메인 스레드 밖에서 하고, 화면을 갱신할 때만 메인으로 돌아온다.

### View와 공용 모듈

- `body`는 이름 붙인 조각(`self.header`, `self.weekPager`)으로 나눈다. 조각은 같은 타입 안의 `private var`나 `private func … -> some View`로 두고, 반복되는 줄은 같은 파일의 `private struct`로 뺀다.
- 화면 상단은 직접 그리지 않고 `.toolbar`에 넣는다. 아이폰 듀오에서 상태바를 피하는 배치를 시스템이 해 준다. 유리 배경은 `dsGlassHidden()`으로 끈다.
- `TabView`를 `NavigationStack`으로 감싸지 않는다. 다른 화면으로 이동하는 탭은 자기 `NavigationStack`을 갖는다.
- 탭바는 이동한 화면이 아니라 이동을 시작하는 쪽에서 숨긴다. 이동한 화면에서 숨기면 돌아온 뒤에야 탭바가 나타난다. 예: `ContentView`의 `ledgerTab`.
- 버튼에서 ViewModel의 비동기 메서드를 부를 땐 `Task { await self.viewModel.selectDate(date) }`처럼 쓴다.
- 아이콘만 있는 버튼에는 `accessibilityLabel`을 붙인다.
- 직접 그린 버튼에는 `.plain` 대신 `.buttonStyle(.dsPlain)`을 쓴다. 누르는 동안의 효과를 모든 버튼에서 같게 하기 위해서다. 내용 위에 떠 있는 `+` 버튼만 예외다.
- DesignSystem 애니메이션은 `Motion` 값을 쓰고, `accessibilityReduceMotion`을 따른다.
- DesignSystem 컴포넌트를 추가하면 `#Preview`와 DS 데모 앱 페이지도 같이 만든다. 데모 페이지는 커밋을 따로 나눈다.
- 여러 곳에서 쓸 뷰는 ViewModel을 받지 않고 필요한 값만 받는다. 예: 상품 전체 대신 `Binding<Data?>`.
- 새 뷰나 함수를 만들기 전에 DesignSystem과 FeatureUtils에 같은 것이 있는지 본다. 예: `AmountFormat`, `DashedDivider`, `ReceiptShape`.
- 다른 기능에서도 쓸 만한 뷰는 지금 한 곳에서만 써도 공용 모듈에 둔다. 예: `RemoteImageView`, `PageControl`.
- DesignSystem 컴포넌트는 기능의 정책을 모른다. 사/사지마를 보일지 A/B를 보일지는 기능 쪽에서 정해서 넘긴다.
- 피그마 Design System 페이지에 있다고 무조건 DesignSystem 모듈에 넣지 않는다. 그 페이지는 공용 부품만이 아니라 앱의 모든 컴포넌트를 모은 목록이다.
  - 모양과 값은 어느 모듈에 두든 피그마 컴포넌트를 그대로 따른다.
  - 둘 곳은 "그 기능을 몰라도 설명되는 부품인가"로 정한다. 그렇다면 DesignSystem, 아니면 그 기능의 Feature에 둔다.
  - 헷갈리면 기능의 규칙이 바뀔 때 그 코드도 고쳐야 하는지 본다. 고쳐야 하면 Feature다.
  - 예: 문구와 색만 받는 말풍선(`speech_tooltip`)은 DesignSystem, 목표 달성/초과를 상태로 갖는 날짜 칸(`date_state`)은 LedgerFeature에 둔다.
- 눌리는 영역은 보이는 영역과 같게 한다. 배경에 패딩을 줬으면 `contentShape`에도 같은 패딩을 준다. 작은 아이콘은 누르기 어려워 `IconButton`이 자리는 24로 두고 눌리는 영역만 넓힌다.

## 뷰 상수

DS 토큰(`.s16`, `.r20` 등)이 없는 숫자 상수만 파일 맨 아래(`#Preview` 위)에 모은다. 토큰은 모으지 않고 그대로 쓴다.

- 레이아웃 값뿐이면 `private enum Layout`에 둔다.
- 성격이 다른 값(애니메이션 시간 등)이 섞이면 `private enum Constant` 안에 `Layout`, `Animation`처럼 성격별 enum을 중첩한다.
- enum에는 한 줄 문서 주석을 달고, 멤버에는 달지 않는다. 이름만으로 뜻이 통하게 짓고, 성격이 다른 값끼리는 빈 줄로 나눈다.

```swift
// MARK: - Constant

/// 홈 캘린더 카드의 Figma 값.
private enum Constant {

    enum Layout {

        static let cellSize: CGFloat = 32
        static let selectionLineWidth: CGFloat = 1.5
    }

    enum Animation {

        static let expandDuration: Double = 0.25
    }
}
```
