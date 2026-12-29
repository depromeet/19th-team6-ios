/// 사진 업로드 실패와 생성 결과를 알 수 없는 경우를 구분한다.
public enum GroupCreationError: Error {

    case photoUploadFailed
    case confirmationUnavailable
}
