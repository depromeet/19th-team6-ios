# 내역추가 (#15) 설계안

작성 2026-12-18. 상태: 검토 대기. 코드는 아직 바꾸지 않았다.

기준: `develop`(`febbdaa`), [피그마 디자인 요약](figma-design.md)의 "내역추가 (02내역추가)" (v2-261218).

## 결정 요약

| 번호 | 정할 것 | 추천안 |
| --- | --- | --- |
| 1 | #15 범위 | 입력, 여러 건 쌓기, "공유하지 않고 기록하기", 홈 반영까지. 공유 시트, 즐겨찾기, 카테고리 "추가" 칸, `+` 메뉴는 뺀다 |
| 2 | 기록 날짜 | 처음엔 홈에서 선택한 날짜. 오른쪽 위 "날짜 수정"을 누르면 날짜를 고를 수 있다. 기록하면 홈이 그 날짜로 옮겨 간다 |
| 3 | Repository | `add(_ transaction:)`를 `add(_ transactions: [Transaction])`로 바꾼다 |
| 4 | UseCase | `AddTransactionsUseCase`, `FetchTransactionCategoriesUseCase`를 새로 둔다. 검증과 도메인 에러는 두지 않는다 |
| 5 | 화면 상태 | 입력 줄과 쌓은 줄 모두 `TransactionDraft`. `Transaction`은 기록할 때 만든다. 단계는 draft 안의 2-case `Step` |
| 6 | 화면 이동 | 홈 ViewModel의 `destination`으로 push. App이 `(Date) -> AddTransactionViewModel`을 넣어 준다 |
| 7 | 홈 반영 | 기록에 성공하면 홈이 기록한 날짜로 옮겨 다시 불러온다 |
| 8 | 입력 제한 | 내용 20자, 금액 99,999,999원. `LedgerPolicy`에 둔다 |

## 1. 범위

#15에서 만드는 것:

- 내역추가 화면: 입력 줄, 카테고리 선택 시트, 카테고리 변경 시트, 내용 입력, 금액 입력, 여러 건 쌓기, 쌓은 줄 삭제(`×`).
- "공유하지 않고 기록하기": 저장하고 홈으로 돌아가 토스트 "작성을 완료했어요"를 띄운다.
- 홈 반영: 돌아온 홈이 기록한 날짜로 옮겨 가고, 캘린더 금액과 일일 내역이 바로 바뀐다.
- 홈 `+` 버튼이 내역추가 화면을 바로 연다.

뺀 것과 이유:

| 뺀 것 | 이유 | #15에서 하는 일 |
| --- | --- | --- |
| "N개 공유하기"와 "그룹에 공유" 시트 | 내역을 채팅방에 공유한 결과를 저장할 모델이 없다. LedgerFeature가 GroupDomain에 의존해야 하는지도 정해야 한다. 공유 결과를 보여 줄 채팅방 화면도 아직 없다 | 버튼은 디자인대로 두고 비활성으로 둔다. `// TODO:`를 남긴다 |
| 즐겨찾기 칩 | 즐겨찾기 모델, 저장소, 마이 > 내 즐겨찾기 화면이 같이 필요하다. 칩을 누르면 무엇이 되는지도 미확인이다 | 영역을 비워 두고 `// TODO:`를 남긴다 |
| 카테고리 시트의 "추가" 칸 | 디자인상 카테고리 추가는 마이로 옮겨 갔고, 이 칸이 어디로 가는지 미확인이다 | 칸을 그리지 않는다 |
| 홈 `+` 메뉴(살까말까 / 뭐살까 / 지출 기록하기) | 살까말까 작성 화면과 이어지는 기능 간 이동이다 | `+`가 내역추가를 바로 연다. 메뉴가 생기면 "지출 기록하기"에 같은 이동을 붙인다 |

버린 안: 공유 시트 UI만 먼저 만들고 저장은 하지 않는 안. 공유한 것처럼 토스트가 뜨지만 아무 데도 남지 않아서, CLAUDE.md 데이터 방침의 "작동하는 것처럼"과 어긋난다.

## 2. 기록 날짜

처음 날짜는 홈의 `LedgerHomeViewModel.selectedDate`다. 오른쪽 위 텍스트 버튼 "날짜 수정"을 누르면 날짜 선택 시트가 뜨고, 고른 날짜가 화면의 날짜가 된다. 제목("12월 18일 (금)")은 날짜를 보여 주기만 한다. 쌓은 줄은 모두 화면의 날짜 하나로 저장한다. (2026-12-18 검토: 제목을 눌러도 아무 일도 없는 건 이상하다는 의견으로 날짜 변경을 넣음. 2026-12-19: v2 프레임에 "날짜 수정" 버튼이 추가돼 진입점을 이 버튼으로 바꿈)

- `selectedDate`의 처음 값은 오늘이라, 날짜를 건드리지 않은 사용자는 오늘로 기록한다.
- 고를 수 있는 범위는 홈 캘린더와 같다. 오늘 이후와 최소 지원 연도(`LedgerPolicy.minimumSupportedYear`) 1월 1일 이전은 고를 수 없다. 지금 이 규칙은 `LedgerHomeViewModel`의 `isFuture(_:)`, `firstSupportedDay`에 있다. 두 화면이 같이 쓰도록 판단을 한 곳으로 옮기고, 홈 쪽 코드는 그 판단을 부르게 바꾼다.
- 날짜 선택 시트 UI는 v2에 없다. 261207 내역 수정의 `07날짜선택`(`3204:42858`)을 기준으로 만든다. 이 프레임은 아직 열어 보지 않았다.

날짜를 바꿀 수 있게 되면서 함께 바뀐 것:

- 쌓은 줄에 날짜를 넣지 않는다. 줄을 쌓은 뒤 날짜를 바꾸면 쌓은 줄도 새 날짜로 기록돼야 해서, `Transaction`은 `record()`에서 화면의 날짜로 만든다(5장).
- 기록하면 홈이 기록한 날짜로 옮겨 가 다시 불러온다. 홈에서 보던 날과 다른 날에 기록했는데 `refresh()`만 부르면 방금 기록한 내역이 홈에 안 보이기 때문이다. `onRecord`가 기록한 날짜를 넘긴다(6장, 7장).
  - 기존 `selectDate(_:)`는 같은 날이면 다시 불러오지 않는다. 같은 날이어도 다시 불러오는 메서드(예: `showRecordedDate(_:)`)를 따로 둔다.

버린 안: 항상 오늘로 기록하는 안. 지난 날을 보고 있다가 기록하면 다른 날에 들어간다.

## 3. Repository: 여러 건을 한 번에 추가

`TransactionRepository.add(_ transaction: Transaction)`를 `add(_ transactions: [Transaction])`로 바꾼다. `MockTransactionRepository`는 `append(contentsOf:)`로 구현한다.

- 이 화면은 "기록하기" 한 번에 여러 건을 저장한다.
- 단건 `add`를 여러 번 부르면 중간에 실패했을 때 앞 건만 저장된다. 사용자가 다시 누르면 앞 건이 두 번 들어간다.
- 지금 `add`를 부르는 곳은 없다(`grep`으로 확인). 바꿔도 깨지는 호출부가 없다.

버린 안: UseCase가 단건 `add`를 돌리는 안. 위의 일부 저장 문제가 그대로 남는다.

서버 API가 정해지면 다시 본다. 서버가 단건 API만 주면 Repository 구현 안에서 나눠 보내고, 프로토콜은 그대로 둔다.

## 4. UseCase와 도메인 모델

새로 둘 것 (`TransactionDomain`):

```swift
public protocol AddTransactionsUseCase: Sendable {
    func execute(_ transactions: [Transaction]) async throws
}

public protocol FetchTransactionCategoriesUseCase: Sendable {
    func execute() async throws -> [TransactionCategory]
}
```

- 두 UseCase 모두 Repository를 그대로 부른다.
- 검증과 도메인 에러는 두지 않는다. 빈 목록, 금액 0, 빈 내용은 화면이 버튼을 비활성으로 두고 ViewModel 메서드의 `guard`로 막는다. 이 UseCase를 부르는 곳은 내역추가 화면 하나라, UseCase에서 다시 검사하면 화면이 처리할 실패 경로만 늘어난다. (2026-12-18 검토로 뺌)
  - 버린 안: UseCase가 검사하고 `TransactionValidationError`를 던지는 안. PR #18 리뷰("등록할 때 필요한 검증은 UseCase에서")를 따른 안이었다.
  - 다시 볼 때: 내역 수정처럼 같은 UseCase를 부르는 화면이 둘 이상 생겨 같은 검사가 여러 화면에 생기면.
- 20자, 99,999,999원 같은 입력 제한도 화면이 정한다(CLAUDE.md).
- `FetchTransactionCategoriesUseCase`를 따로 두는 이유: 같은 모양의 `FetchMyGroupsUseCase`가 있고, `LedgerHomeViewModel`도 Repository를 직접 받지 않고 UseCase만 받는다.
- 새 도메인 모델은 만들지 않는다. 화면이 기존 `Transaction(categoryID:amount:content:date:)`로 내역을 만들어 넘긴다. "같은 개념을 여러 타입으로 나누지 않는다"를 따른다.

버린 안: `TransactionRegistrationRequest` 같은 도메인 입력 타입. `Transaction`과 필드가 같아 같은 개념이 둘이 된다. 서버가 생성 요청과 내역 응답을 다르게 주는 게 확인되면 그때 나눈다.

## 5. 화면 상태 (`AddTransactionViewModel`)

`LedgerFeature/Sources/AddTransaction/`에 둔다. `@MainActor @Observable public final class`.

| 상태 | 타입 | 내용 |
| --- | --- | --- |
| `recordDate` | `Date` | 기록할 날짜. 처음 값은 홈이 넘기고, 날짜 선택 시트에서 바꾼다 |
| `categories` | `[TransactionCategory]` | 시트에 보여 줄 전체 카테고리. 지출과 수입은 시트의 토글로 거른다 |
| `currentDraft` | `TransactionDraft` | 입력 줄. 카테고리, 내용, 금액 |
| `addedDrafts` | `[TransactionDraft]` | 쌓은 줄. "추가하기"를 통과해 카테고리, 내용, 금액이 모두 있다. 먼저 추가한 줄이 위 |
| `isRecording` | `Bool` | 저장 중. 버튼을 두 번 못 누르게 한다 |

무엇을 띄우고 있는지(시트, 나가기 확인 팝업, 저장 실패 알림)는 ViewModel에 두지 않고 View의 `@State`가 든다. 보여 주는 상황에 대한 정보라 View의 일이다. ViewModel은 판단에 쓸 값(`hasUnsavedInput`)과 결과(`record()`의 반환과 에러)만 준다. (2026-12-19 검토로 `presentedSheet`, `isShowingDiscardConfirmation`, `isShowingRecordFailure`를 뺌)

- 카테고리 시트가 "카테고리 선택 / 다음으로"인지 "카테고리 변경 / 변경하기"인지는 `currentDraft.category`가 비었는지로 가르고, 시트 View가 띄울 때 `@State`로 한 번 받아 고정한다. 시트가 내려가는 동안 문구가 바뀌지 않게 하려는 것이다.

`TransactionDraft`:

```swift
struct TransactionDraft: Identifiable {
    let id: UUID
    var category: TransactionCategory?   // nil이면 빈 입력 줄. 줄을 누르면 카테고리 선택 시트
    var content: String
    var amount: Int
    private(set) var step: Step = .content

    enum Step {
        case content   // 버튼 "금액 입력하기"
        case amount    // 버튼 "추가하기"
    }

    /// 카테고리와 내용이 있으면 금액 단계로 넘어간다.
    mutating func proceedToAmount()
}
```

- 단계 값이 필요한 이유: 금액 입력 중에 내용 칸을 다시 눌러도 버튼은 "추가하기" 그대로다(`05가격입력_03내용수정`). 버튼 문구는 키보드가 지금 어느 칸에 있는지가 아니라 어느 단계까지 왔는지를 따른다. 단계는 draft가, 키보드 포커스는 View의 `@FocusState`가 따로 든다. 단계가 바뀌면 View가 포커스를 옮긴다.
- 단계를 draft 안에 두는 이유: "추가하기" 뒤에 `currentDraft = TransactionDraft()`로 비우면 단계도 같이 처음으로 돌아간다. ViewModel에 따로 두면 비울 때마다 같이 되돌려야 한다.
- 단계는 `.content`, `.amount` 둘뿐이다. 카테고리를 골랐는지는 `category == nil`이 맡는다. 같은 사실을 두 곳에 두지 않는다.
- 남는 약점: 카테고리가 없는데 `.amount`인 상태를 타입이 막지 못한다. 단계를 바꾸는 길을 `proceedToAmount()` 하나로 두고, 그 안의 `guard`로 막는다.
- 버린 안 (2026-12-18 검토):

  | 안 | 버린 이유 |
  | --- | --- |
  | `DraftStep` 3-case enum을 ViewModel에 둔다 | 첫 case `choosingCategory`가 `category == nil`과 같은 뜻이라 두 값이 어긋날 수 있다 |
  | `amount: Int?`의 `nil`로 단계를 나타낸다 | `nil`과 `0`의 차이가 단계라는 뜻을 몰래 담는다. 금액을 지우려고 `nil`을 넣으면 단계도 돌아간다 |
  | 단계 없이 포커스를 따른다 | 금액 단계에서 내용을 고치면 버튼이 "금액 입력하기"로 돌아가 프레임과 달라진다 |
  | draft 자체를 enum(`.empty`, `.content`, `.amount`)으로 둔다 | 잘못된 상태는 막히지만, 내용 수정과 카테고리 변경과 TextField 바인딩이 모두 `switch`를 거친다. 쌓은 줄을 담을 타입이 하나 더 생긴다 |

- 쌓은 줄을 `TransactionDraft`로 두는 이유: 줄을 쌓은 뒤에도 화면 날짜를 바꿀 수 있어서, 쌓을 때 날짜가 든 `Transaction`을 만들면 날짜가 틀어진다. `record()`에서 `TransactionDraft.makeTransaction(date: self.recordDate)`로 한 번에 만든다. 처음엔 `[CategorizedTransaction]`으로 쌓을 생각이었지만 날짜 선택이 들어오며 바꿨다.
- `TransactionDraft`는 Feature 안 struct다. 이름은 PR #12 리뷰(작성 중인 것은 `Draft`)를 따른다.
- 저장에 성공하면 `addedDrafts`를 비운다. PR #12 리뷰에서 안내창을 닫으면 저장 버튼이 다시 켜져 같은 글이 두 번 저장된 일이 있었다. 비우면 `canRecord`가 저절로 꺼져서, 홈이 화면을 닫지 않아도 다시 저장되지 않는다. 처음엔 `hasRecorded`를 따로 둘 생각이었지만, 같은 일을 하는 상태를 하나 더 두지 않으려고 뺐다(2026-12-19 검토).
- 지출과 수입은 고른 카테고리의 `type`을 따른다. 변경 시트에서 수입 카테고리를 고르면 금액 표기가 `-4,500 원`에서 `+4,500 원`으로 바뀐다. 별도 지출/수입 값을 두지 않는다.

메서드 (ViewModel이 하는 일로 짓는다):

| 메서드 | 하는 일 |
| --- | --- |
| `loadIfNeeded()` | 카테고리를 한 번만 불러온다 |
| `selectDate(_:)` | 고른 날짜를 화면 날짜로 바꾼다. 고를 수 없는 날짜는 무시한다 |
| `selectCategory(_:)` | 시트에서 고른 카테고리를 입력 줄에 넣는다. 입력 줄의 단계는 그대로 둔다 |
| `updateContent(_:)`, `updateAmount(_:)` | 입력 제한을 지키며 값을 바꾼다 |
| `proceedToAmount()` | `currentDraft.proceedToAmount()`를 부른다 |
| `addDraft()` | 입력 줄을 `addedDrafts`에 쌓고 입력 줄을 비운다 |
| `removeAddedDraft(id:)` | 쌓은 줄을 지운다 |
| `record()` | 쌓은 줄을 화면 날짜로 저장한다. 성공하면 쌓은 줄을 비우고 `onRecord(recordDate)`를 부르고 `true`, 기록할 수 없는 상태면 `false`, 저장하지 못하면 에러를 던진다 |

시트 안 선택(지출/수입 토글, 고른 칸)은 "다음으로"나 "변경하기"를 누를 때만 넘긴다. 기존 `MonthPickerSheet`가 같은 방식이다.

DesignSystem에 새로 넣을 것은 없다. `ReceiptCard`, `CategoryIcon`, `SegmentedControl`, `DSButtonStyle`, `DSTextButtonStyle`, `AmountFormat`을 쓴다. 카테고리 시트와 입력 줄은 LedgerFeature 안에 둔다. 다른 기능이 쓰게 되면 그때 옮긴다.

쌓은 줄은 홈 일일 내역의 `TransactionRow`와 따로 만든다. 모양은 비슷하지만(아이콘, 내용, 금액) 쌓은 줄은 아직 저장하지 않은 줄이라 지우기(`×`)만 하고, 홈 줄은 저장된 내역이라 누르면 수정으로 가며 카테고리 이름 줄이 더 있다. 앞으로 바뀌는 이유가 달라서 합치지 않는다. (2026-12-19 검토)

## 6. 화면 이동

```swift
// LedgerHomeViewModel
private(set) var destination: Destination?

public enum Destination: Hashable {
    case addTransaction(AddTransactionViewModel)
}

public init(
    fetchMonthlyAchievement: ...,
    fetchDailyTransactions: ...,
    makeAddTransactionViewModel: @escaping @MainActor (Date) -> AddTransactionViewModel,
    ...
)

func startAddingTransaction()   // show(.addTransaction(make(selectedDate)))
private func show(_ destination: Destination)   // onRecord를 [weak self]로 연결하고 destination에 넣는다
func closeDestination()   // destination = nil
```

- `Destination`은 `==`와 `hash(into:)`를 직접 구현해 ViewModel 인스턴스(`===`, `ObjectIdentifier`)로 비교한다. `AddTransactionViewModel`에는 `Hashable`을 붙이지 않는다. 화면 이동 때문에 생긴 요구를 ViewModel이 몰라도 되게 하려는 것이다. PR #38의 `GroupHomeViewModel.Destination`과 같다. (2026-12-19 검토)
- `destination`은 `private(set)`이다. `LedgerHomeView`가 `Binding`을 직접 만들어, 화면이 닫혀 `nil`이 들어오면 `closeDestination()`을 부른다. PR #38의 `GroupHomeView`와 같다.

- `LedgerHomeView`가 `NavigationStack`과 `navigationDestination(item:)`으로 push한다.
- 탭바는 홈(루트)이 `destination`이 있는지로 숨긴다. 내역추가 화면이 스스로 숨기면 돌아온 뒤에야 탭바가 나타나 어색했다. MVP의 `GroupHomeView`도 같은 이유로 루트가 정한다. PR #38의 상세 화면은 스스로 숨겨서 방식이 다르다. (2026-12-19)
- `AddTransactionViewModel`에 필요한 UseCase는 App이 안다. 하나뿐인 Mock 저장소를 App이 만들기 때문이다(CLAUDE.md 데이터 방침). 날짜는 여는 순간 홈이 안다. 그래서 App이 "날짜를 받아 ViewModel을 만드는 클로저"를 넣어 준다. 클로저는 `DIContainer+App`에서 `LedgerHomeViewModel`을 등록할 때 같이 만들고, 안에서 `container.resolve`로 UseCase를 꺼낸다. 데모 앱은 같은 클로저를 직접 만든다. PR #38의 `makeShouldIBuyDetailViewModel`과 같다. (2026-12-19: develop에 DI 컨테이너가 들어와 rebase하며 바꿈)
- 화면을 닫는 건 내역추가 View가 `@Environment(\.dismiss)`로 한다. `navigationDestination(item:)`이 닫힐 때 `destination`을 `nil`로 돌려놓는다. 확인 팝업을 띄울지는 View가 `hasUnsavedInput`으로 정하고, 저장 중(`isRecording`)에는 닫기 버튼을 막는다. 기록에 성공하면 View가 닫는다. 홈은 바인딩으로 닫힌 것을 알게 되니 따로 알려 줄 필요가 없다. (2026-12-19 검토로 `onClose`를 뺌: 무엇을 띄우고 닫는지는 View의 일이다. PR #38의 상세 화면은 `onClose`로 ViewModel을 거쳐 닫아서 방식이 다르다)
- 홈은 만든 ViewModel의 `onRecord`를 연결한다. 넘겨받은 날짜로 옮겨 다시 불러온다(2장). `onRecord`는 init으로 받지 않고 만든 뒤에 넣는다. init으로 받으면 만들기 클로저가 인자를 하나 더 받아 그대로 넘겨야 한다. 연결은 홈의 `show(_:)` 한 곳에서 한다. 홈이 `destination`으로 내역추가 ViewModel을 들고 그 ViewModel의 클로저가 홈을 잡지만, 화면이 닫히면 `destination`이 `nil`이 돼 고리가 풀린다. (2026-12-19 검토)
- 같은 방식이 팀원 브랜치 `feat/#5-should-i-buy-detail`(PR #38, 2026-12-19 기준 열려 있음)의 `GroupHomeViewModel.Destination`, `makeShouldIBuyDetailViewModel`에 있다. develop에는 아직 기능 안 화면 이동 선례가 없다.

버린 안:

| 안 | 버린 이유 |
| --- | --- |
| `fullScreenCover` | 디자인의 왼쪽 위 `<`는 push 모양이다. #5와 이동 방식이 갈린다. 모달 안에서는 App 탭 화면에 붙은 토스트가 가려진다(2026-12-19 시도 후 되돌림) |
| App의 `NavigationStack`에서 push (`feat/#3` 방식) | App이 가계부 화면 흐름을 알게 된다. 데모 앱에서는 이동을 따로 다시 짜야 한다. PR #12 리뷰에서 데모에서 작성 화면을 못 여는 문제가 지적됐다 |
| 홈 ViewModel이 UseCase를 받아 직접 만든다 | 홈이 내역추가의 의존을 모두 끌고 온다. 내역추가에 UseCase가 늘 때마다 홈 init이 바뀐다 |

## 7. 홈 반영과 토스트

- 기록에 성공하면 홈이 기록한 날짜를 선택 날짜로 두고 다시 불러온다(2장). 다시 불러오는 일은 기존 `refresh()`가 하는 일과 같다. `refresh()`의 문서 주석에 "내역을 추가, 수정, 삭제한 화면이 저장 콜백에서 부른다"라고 이미 적혀 있다.
- 데모 앱도 App처럼 토스트 목록을 `@State`로 들고 `.toastStack`과 `.environment(\.showToast, …)`를 붙인다. DesignSystem 데모의 `ToastPage`와 같은 방식이다. 데모에서도 토스트를 확인하기 위해서다. (2026-12-19 검토)
- 토스트 "작성을 완료했어요"는 내역추가 View가 `@Environment(\.showToast)`로 띄운다. `record()`가 `true`를 돌려주면 그 자리에서 띄운다. 버튼의 `Task` 안에서 `await` 전에 `showToast`를 지역 변수로 잡아 둔다. 화면이 닫힌 뒤에는 Environment를 읽을 수 없어서다. (2026-12-19 검토: ViewModel이 토스트 상태를 들거나 토스트 함수를 받는 안은 버림. 상태는 되돌려야 하고 화면이 닫힐 때 `onChange`가 안 불릴 수 있다. 함수를 받으려면 App 조립을 바꾸거나 나중에 넣는 콜백이 하나 더 생긴다. 토스트를 띄우는 건 View의 일이다) 토스트 목록은 App의 탭 루트에 있어서 화면이 닫혀도 남는다. 문구는 화면이 정한다.
- 저장 실패: 화면에 머물고 입력을 그대로 둔다. `record()`가 던진 에러를 View가 받아 alert로 알린다. 실패 디자인이 없어 View에 `// TODO:`를 남긴다. 홈의 조회 실패는 `.task`나 날짜 이동 안에서 일어나 View가 결과를 받을 자리가 없어서 ViewModel이 알림 상태를 들지만, `record()`는 버튼에서 직접 불러 결과를 받으므로 사정이 다르다.

버린 안: `feat/#5`처럼 Repository를 Combine으로 구독하는 안. TransactionDomain의 조회 UseCase를 모두 바꿔야 한다. 지금 내역을 바꾸는 곳은 이 화면 하나라 콜백으로 충분하다. 다른 탭(채팅방 공유, 내역 수정)에서도 내역이 바뀌기 시작하면 다시 본다.

## 8. 입력 제한

`LedgerPolicy`에 둔다. 내역 수정 화면도 같은 값을 쓸 예정이다.

```swift
static let maximumContentLength = 20
static let maximumAmount = 99_999_999
```

- 261207 내역 수정 기준이다. v2 내역추가 프레임에는 없다(미확인).
- 내용이 20자를 넘는 입력은 받지 않고 이전 값을 둔다. 이미 쓴 내용은 지우지 않는다. PR #12 리뷰("200자를 채운 뒤 앞에 글자를 넣으면 마지막 글자가 사라져요")를 따른다.
- 금액이 최대를 넘으면 이전 값을 두고 토스트 "최대 99,999,999원까지 입력할 수 있어요"(261207 문구)를 띄운다. `updateAmount(text:)`가 최대를 넘었을 때만 `true`를 돌려주고, View가 그때 띄운다.
- 금액은 `Int`로 들고, 붙여넣은 값은 숫자와 쉼표만 있을 때만 받는다. PR #12 리뷰("`10,000~15,000원`을 넣으면 `10,000원`으로 저장돼요")를 따른다.
- "금액 입력하기"는 내용이 비면, "추가하기"는 금액이 0이면 비활성이다.

## 커밋 계획

| 순서 | 커밋 | 바뀌는 곳 |
| --- | --- | --- |
| 1 | `[feat] #15 내역 여러 건 추가와 카테고리 조회 UseCase 추가` | TransactionDomain (Repository, UseCase 2개), TransactionDataProvider (Mock) |
| 2 | `[feat] #15 내역추가 화면 상태 추가` | `AddTransactionViewModel`, `TransactionDraft`, `LedgerPolicy` |
| 3 | `[feat] #15 내역추가 화면 UI 구현` | `AddTransactionView`, 카테고리 시트, 입력 줄 |
| 4 | `[feat] #15 가계부 홈에서 내역추가 화면 연결` | `LedgerHomeViewModel`, `LedgerHomeView`, App `ContentView`, `LedgerFeatureDemoApp` |

`Project.swift`는 바뀌지 않는다. LedgerFeature는 이미 TransactionDomain에 의존한다.

## 기획에 물어볼 것

#15 구현을 막지는 않는다. 위 추천안으로 만들고, 답이 다르면 해당 부분만 바꾼다.

- 홈에서 지난 날을 골라 둔 채 `+`를 누르면 그 날짜로 기록하는지. 날짜를 바꾸는 진입점은 v2의 "날짜 수정" 버튼으로 확인했다. v2 날짜 선택 시트 UI가 있는지.
- 쌓은 줄의 순서(먼저 추가한 줄이 위인지 아래인지).
- 내용 20자, 금액 99,999,999원을 내역추가에도 쓰는지.
- 입력한 게 있을 때 `<`를 누르면 나가기 확인 팝업(261207 문구)을 띄우는지. 이 설계는 띄우는 쪽이다.
- 통계 화면에 기록 시각("오후 12:30")이 필요하다. 지금 `Transaction.date`는 날짜만 의미가 있다. 시각을 어디서 받을지는 통계 작업 때 정한다.

## 확인한 것 / 확인 못 한 것

확인한 것:

- develop의 TransactionDomain, TransactionDataProvider, BudgetDomain, GroupDomain, LedgerFeature 전체, App `ContentView`, Ledger 데모 앱, Tuist 모듈 정의.
- `TransactionRepository.add`를 부르는 곳이 없다.
- 팀원 브랜치 `feat/#3-create-should-i-buy-post`(PR #12, #18 닫힘)의 작성 흐름과 리뷰, `feat/#5-should-i-buy-detail`(PR 없음)의 화면 이동 방식, `MVP-ledger`의 내역추가 동작.
- DesignSystem에 바텀시트 틀 컴포넌트는 없다. 시트는 `MonthPickerSheet`처럼 기능 안에서 만든다.

확인 못 한 것:

- 피그마 원본은 열지 않았다. `figma-design.md` 요약만 봤다.

함께 발견한 것(#15에서 손대지 않음): `Transaction`과 `TransactionCategory`의 필드가 `public var`라 CLAUDE.md "값을 바꾸는 길은 하나로 둔다"와 어긋난다. `MockTransactionRepository.moveTransactions`가 `categoryID`를 직접 바꾼다.
