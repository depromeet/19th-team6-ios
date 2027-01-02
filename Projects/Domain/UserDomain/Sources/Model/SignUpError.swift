/// 가입을 마치지 못한 이유다. 사용자가 다음에 할 일이 달라지는 경우만 나눈다.
public enum SignUpError: Error {

    /// 이름이나 동의 항목을 서버가 받아들이지 않아 입력을 다시 확인해야 한다.
    case invalidSubmission
    /// 이미 가입을 마친 계정이라 새로 저장하지 않았다. `SignUpUseCase`가 저장된 정보를 조회해 처리한다.
    case alreadyRegistered
    /// 인증이 만료되어 다시 로그인해야 한다.
    case authenticationRequired
    /// 서버에 닿지 못해 인터넷 연결을 확인해야 한다.
    case disconnected
    /// 일시적인 실패라 같은 입력으로 다시 시도할 수 있다.
    case unavailable
}
