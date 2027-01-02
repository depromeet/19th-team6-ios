import Foundation

import Network
import ShouldIBuyDomain

// MARK: - APIClient + ShouldIBuyError

// TODO: 내역, 예산에도 도메인 에러를 둘 때, 에러를 어디서 어떻게 바꿀지 다시 정하고 회원가입과 함께 맞춘다.

extension APIClient {

    /// 요청을 보내고, 실패하면 `ShouldIBuyError`로 바꿔 던진다. 취소는 실패가 아니라 `CancellationError`로 바꾼다.
    func sendShouldIBuy<Response>(_ endpoint: Endpoint<Response>) async throws -> Response {
        do {
            return try await self.send(endpoint)
        } catch {
            throw Self.shouldIBuyFailure(from: error)
        }
    }

    /// 네트워크 실패를 살까말까의 실패로 나눈다. 예: 오프라인 → `disconnected`, 서버의 500 → `unavailable`.
    static func shouldIBuyFailure(from error: NetworkError) -> any Error {
        switch error {
        case let .transport(reason) where reason.code == .cancelled:
            CancellationError()
        case .transport:
            ShouldIBuyError.disconnected
        default:
            ShouldIBuyError.unavailable
        }
    }
}
