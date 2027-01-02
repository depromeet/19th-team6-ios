// MARK: - SocialCredential

/// 소셜 계정의 주인임을 증명하는 값이다. 소셜 인증을 마치면 받고, 우리 서버에 로그인할 때 한 번만 쓴다.
/// 로그인 방식마다 증명하는 값이 달라서, 방식과 값을 따로 두지 않고 한 case에 묶는다.
public enum SocialCredential: Sendable {

    /// 카카오가 발급한 accessToken이다. 우리 서버의 accessToken과 다르다.
    case kakao(accessToken: String)

    // TODO: #98에서 애플 로그인을 붙이면 `apple` case를 추가한다.
}
