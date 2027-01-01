/// 초대코드로 가입할 수 없는 이유다.
public enum GroupJoinError: Error {

    case invalidCode

    /// 이미 이 방에 참여하고 있다.
    case alreadyJoined
}
