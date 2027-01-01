import Network
import UserDomain

// MARK: - SignUpAPI

/// 소셜 로그인으로 인증된 회원의 가입 요청을 만든다.
enum SignUpAPI {

    /// 도메인에서 검증한 실제 선택값을 가입 요청에 담는다.
    static func completeOnboarding(_ submission: SignUpSubmission) -> Endpoint<MyInfoResponse> {
        Endpoint(path: "/api/v1/members/me/onboarding", method: .post, body: OnboardingRequest(submission))
    }

    /// 가입 응답을 받지 못하고 재시도한 경우 기존 회원 정보를 확인한다.
    static func fetchMyInfo() -> Endpoint<MyInfoResponse> {
        Endpoint(path: "/api/v1/members/me")
    }
}
