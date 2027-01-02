import MoongChiNetwork

// MARK: - FixedAccessTokenProvider

// TODO: 로그인을 붙이면 이 타입을 지운다. 테스트 전용 계정의 토큰이라 노출되는 걸 알고 그때까지만 임시로 둔다.
/// 테스트 전용 계정의 토큰을 그대로 돌려주는 구현. 로그인을 붙이기 전까지 서버 API를 부를 때 쓴다.
nonisolated struct FixedAccessTokenProvider: AccessTokenProvider {

    /// 테스트 전용 계정의 accessToken.
    private let token = "eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjY2Y2NWVjYi00MDc2LTRlMTQtYjE2NS1lMDY5MWFjODIwOWIiLCJzdWIiOiIxIiwidHlwZSI6IkFDQ0VTUyIsImlhdCI6MTc5NzY2OTQzMywiZXhwIjo0OTUxMjY5NDMzfQ.A6ajXuKqEssyzWlQHxapCJXKUBjGkJTB1iBTpq5dkfU"

    func accessToken() async -> String? {
        self.token
    }

    /// 고정 토큰은 새로 받을 수 없다.
    func renewedAccessToken(replacing rejectedToken: String) async throws(NetworkError) -> String? {
        nil
    }
}
