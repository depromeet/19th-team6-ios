// MARK: - GreetingFetching

/// 화면에 보여 줄 인사말을 가져오는 규약. 구현은 GreetingData 모듈에 둔다.
public protocol GreetingFetching: Sendable {

    /// 인사말을 가져온다.
    func fetchGreeting() async throws -> String
}

#if DEBUG

    // MARK: - SampleGreetingFetcher

    /// 가짜 인사말을 돌려주는 구현. 데모 앱에서 화면을 확인할 때 쓴다.
    public struct SampleGreetingFetcher: GreetingFetching {

        /// 가짜 구현을 만든다.
        public init() {}

        public func fetchGreeting() async throws -> String {
            "데모 인사말이에요."
        }
    }
#endif
