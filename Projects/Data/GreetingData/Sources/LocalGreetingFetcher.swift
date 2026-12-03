import GreetingDomain

/// 기기 안의 고정 문구를 돌려주는 구현.
public struct LocalGreetingFetcher: GreetingFetching {

    public init() {}

    public func fetchGreeting() async throws -> String {
        "안녕하세요, MoongChi입니다."
    }
}
