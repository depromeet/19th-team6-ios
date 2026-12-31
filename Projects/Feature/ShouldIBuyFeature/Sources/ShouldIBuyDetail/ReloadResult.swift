// MARK: - ReloadResult

/// 글이나 댓글을 다시 불러온 결과. 상세 ViewModel이 에러 토스트를 띄울지 정할 때 쓴다.
enum ReloadResult {

    /// 알릴 실패가 없다. 성공했거나, 취소됐거나, 자리에 실패 화면이 보인다.
    case finished

    /// 조회는 실패했지만 보던 내용이 남아 있어, 화면만 봐서는 실패를 알 수 없다.
    case failedKeepingContent
}
