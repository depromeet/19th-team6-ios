/// 사진 업로드가 실패하면 그룹 생성 요청은 보내지 않는다.
public enum GroupCreationError: Error {

    case photoUploadFailed
}
