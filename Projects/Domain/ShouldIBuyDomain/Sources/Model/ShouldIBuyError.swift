// MARK: - ShouldIBuyError

/// 살까말까 글과 댓글을 불러오거나 바꾸지 못한 이유다. 사용자가 다음에 할 일이 달라지는 경우만 나눈다.
public enum ShouldIBuyError: Error {

    /// 서버에 닿지 못해 인터넷 연결을 확인해야 한다.
    case disconnected

    /// 일시적인 실패라 잠시 뒤 다시 시도할 수 있다.
    case unavailable
}
