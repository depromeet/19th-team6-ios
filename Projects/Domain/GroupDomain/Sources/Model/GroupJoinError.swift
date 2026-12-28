/// 유효한 코드지만 현재 사용자가 가입할 수 없는 이유다.
public enum GroupJoinError: Error {

    /// 이미 이 방에 참여하고 있다.
    case alreadyJoined
}
