import Network
import UserDomain

// MARK: - RemoteSignUpRepository

/// 소셜 인증을 마친 회원의 가입 정보를 등록한다.
public struct RemoteSignUpRepository: Sendable {

    /// 앱이 공유하는 인증 클라이언트다.
    private let client: APIClient
    /// 가입을 마쳤다고 기록할 곳이다. 다음에 앱을 켜면 바로 홈을 열 수 있다.
    private let completionRecord: SignUpCompletionRecord

    /// 회원의 접근 토큰을 제공하는 클라이언트와, 로그인할 때와 같은 가입 기록을 받는다.
    public init(client: APIClient, completionRecord: SignUpCompletionRecord) {
        self.client = client
        self.completionRecord = completionRecord
    }
}

// MARK: - SignUpRepository

extension RemoteSignUpRepository: SignUpRepository {

    /// 온보딩이 완료된 응답에서만 가입 정보를 돌려준다.
    public func signUp(_ submission: SignUpSubmission) async throws -> SignUpRegistration {
        let response: MyInfoResponse
        do {
            response = try await self.client.send(SignUpAPI.completeOnboarding(submission))
        } catch {
            switch error {
            case let .server(400, body) where body?.code == "C001":
                throw SignUpError.invalidSubmission
            case let .server(409, body) where body?.code == "M003":
                throw SignUpError.alreadyRegistered
            default:
                throw Self.failure(from: error)
            }
        }

        return try self.completedRegistration(from: response)
    }

    /// 같은 계정에 저장된 회원 정보를 조회한다.
    public func fetchRegistration() async throws -> SignUpRegistration {
        let response: MyInfoResponse
        do {
            response = try await self.client.send(MyInfoAPI.fetchMyInfo())
        } catch {
            throw Self.failure(from: error)
        }

        return try self.completedRegistration(from: response)
    }
}

// MARK: - 응답 변환

private extension RemoteSignUpRepository {

    /// 온보딩을 마친 회원의 정보만 가입 정보로 바꾸고, 가입을 마쳤다고 기록한다.
    func completedRegistration(from response: MyInfoResponse) throws -> SignUpRegistration {
        guard response.onboardingCompleted else {
            throw SignUpError.unavailable
        }

        self.completionRecord.update(isCompleted: true)
        return response.toRegistration()
    }

    /// 두 요청에 공통인 실패를 나눈다. 취소는 가입 실패가 아니라 `CancellationError`로 바꾼다.
    static func failure(from error: NetworkError) -> any Error {
        switch error {
        case .server(401, _):
            SignUpError.authenticationRequired
        case let .transport(reason) where reason.code == .cancelled:
            CancellationError()
        case .transport:
            SignUpError.disconnected
        default:
            SignUpError.unavailable
        }
    }
}
