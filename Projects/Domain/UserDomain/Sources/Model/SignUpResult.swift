// MARK: - SignUpResult

/// 가입 요청의 결과다. 두 경우 모두 서버에 저장된 가입 정보를 담는다.
public enum SignUpResult: Sendable, Equatable {

    /// 제출한 정보로 가입을 마쳤다. 응답을 받지 못해 다시 보낸 요청도 저장된 값이 같으면 여기에 해당한다.
    case completed(SignUpRegistration)
    /// 이미 가입된 계정이고, 저장된 정보가 제출한 값과 다르다.
    case alreadyRegistered(SignUpRegistration)
}
