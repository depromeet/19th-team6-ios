import Network
import UserDomain

// MARK: - RemoteSignUpRepository

/// 소셜 인증을 마친 회원의 가입 정보를 등록한다.
public struct RemoteSignUpRepository: Sendable {

    /// 앱이 공유하는 인증 클라이언트다.
    private let client: APIClient

    /// 회원의 접근 토큰을 제공하는 클라이언트를 받는다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - SignUpRepository

extension RemoteSignUpRepository: SignUpRepository {

    /// 온보딩이 완료된 응답에서만 가입 정보를 돌려준다.
    public func signUp(_ submission: SignUpSubmission) async throws -> SignUpRegistration {
        let response: MyInfoResponse
        do {
            response = try await self.register(submission)
        } catch {
            switch error {
            case let .server(400, body) where body?.code == "C001":
                throw SignUpError.invalidSubmission
            case .server(401, _):
                throw SignUpError.authenticationRequired
            case let .transport(reason) where reason.code == .cancelled:
                throw CancellationError()
            case .transport:
                throw SignUpError.disconnected
            default:
                throw SignUpError.unavailable
            }
        }

        guard response.onboardingCompleted else {
            throw SignUpError.unavailable
        }

        return response.toDomain()
    }

    /// 이미 처리된 요청은 다시 등록하지 않고 같은 계정에 저장된 정보를 조회한다.
    private func register(_ submission: SignUpSubmission) async throws(NetworkError) -> MyInfoResponse {
        do {
            return try await self.client.send(SignUpAPI.completeOnboarding(submission))
        } catch let .server(409, body) where body?.code == "M003" {
            return try await self.client.send(SignUpAPI.fetchMyInfo())
        }
    }
}
