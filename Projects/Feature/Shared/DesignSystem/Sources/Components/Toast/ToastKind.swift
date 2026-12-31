// MARK: - ToastKind

/// 토스트가 알리는 결과의 종류. 아이콘과 아이콘 색이 달라진다.
public enum ToastKind: Sendable {

    /// 동작이 끝났음을 알린다. 초록 체크 아이콘이다.
    case success

    /// 동작이 실패했음을 알린다. 빨간 엑스 아이콘이다.
    case failure
}
