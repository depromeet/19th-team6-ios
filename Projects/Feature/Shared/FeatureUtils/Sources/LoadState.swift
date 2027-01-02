// MARK: - LoadState

/// 화면이 조회한 값의 상태. 로딩 중, 로드됨, 에러 중 하나이고, 값은 로드됨일 때만 있다.
/// 상태는 직접 대입하지 않고 `startLoading()`, `receive(_:)`, `fail(_:)`로 바꾼다.
///
/// ```swift
/// self.loadState.startLoading()
/// do {
///     let comments = try await self.fetchComments.execute(shouldIBuyID: id)
///     self.loadState.receive(comments)
/// } catch {
///     self.loadState.fail()
/// }
/// ```
public enum LoadState<Value> {

    /// 아직 받은 값이 없고, 받는 중이다. 에러에서 다시 불러올 때도 여기에 해당한다.
    case loading

    /// 받은 값이 있다. 받은 목록이 비어 있어도 여기에 해당한다.
    case loaded(Value)

    /// 받은 값이 없고, 마지막 조회가 실패했다. 실패한 이유를 담는다.
    case failed(FailureReason)
}

// MARK: - 상태에서 꺼내기

public extension LoadState {

    /// 받은 값. 로드됨이 아니면 `nil`이다.
    var value: Value? {
        guard case let .loaded(value) = self else { return nil }

        return value
    }

    /// 받은 값 없이 조회가 실패했는지. 다시 조회할지 정할 때 쓴다.
    var isFailed: Bool {
        guard case .failed = self else { return false }

        return true
    }
}

// MARK: - 상태 바꾸기

public extension LoadState {

    /// 조회를 시작할 때 부른다. 에러였으면 로딩 중으로 바꾼다. 받은 값이 있으면 그대로 둔다.
    mutating func startLoading() {
        guard self.isFailed else { return }

        self = .loading
    }

    /// 값을 받았을 때 부른다. 어떤 상태였든 새 값을 담은 로드됨이 된다.
    mutating func receive(_ value: Value) {
        self = .loaded(value)
    }

    /// 조회가 실패했을 때 부른다. 받은 값이 있으면 그대로 두고, 없으면 에러로 바꾼다. 이유를 구분하지 않는 화면은 `reason`을 생략한다.
    mutating func fail(_ reason: FailureReason = .unavailable) {
        guard case .loading = self else { return }

        self = .failed(reason)
    }
}
