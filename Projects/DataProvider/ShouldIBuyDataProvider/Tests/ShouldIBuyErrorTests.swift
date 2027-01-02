import Foundation
import Testing

import MoongChiNetwork
@testable import ShouldIBuyDataProvider
import ShouldIBuyDomain

// MARK: - ShouldIBuyErrorTests

/// 네트워크 실패가 살까말까의 실패로 바뀌는지 확인한다.
struct ShouldIBuyErrorTests {

    /// 서버에 닿지 못하면 연결 문제다.
    @Test(arguments: [URLError.Code.notConnectedToInternet, .networkConnectionLost, .timedOut])
    func disconnected(code: URLError.Code) {
        let failure = APIClient.shouldIBuyFailure(from: .transport(URLError(code)))
        #expect(failure as? ShouldIBuyError == .disconnected)
    }

    /// 서버가 에러로 답하거나 요청을 만들지 못하면 일시적인 실패다.
    @Test(arguments: [NetworkError.server(statusCode: 500, body: nil), .invalidRequest])
    func unavailable(error: NetworkError) {
        #expect(APIClient.shouldIBuyFailure(from: error) as? ShouldIBuyError == .unavailable)
    }

    /// 취소한 요청은 실패로 보지 않는다.
    @Test func cancelled() {
        #expect(APIClient.shouldIBuyFailure(from: .transport(URLError(.cancelled))) is CancellationError)
    }
}
