import Network
import UserDomain

// MARK: - SignUpAPI

/// 소셜 로그인으로 인증된 회원의 가입 요청을 만든다.
enum SignUpAPI {

    /// 도메인에서 검증한 실제 선택값을 가입 요청에 담는다.
    static func completeOnboarding(_ submission: SignUpSubmission) -> Endpoint<MyInfoResponse> {
        Endpoint(path: "/api/v1/members/me/onboarding", method: .post, body: OnboardingRequest(submission))
    }
}
