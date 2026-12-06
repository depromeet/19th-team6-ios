import ShouldIBuyDomain

// MARK: - DemoScenario

/// 데모 화면에서 고를 수 있는 살까말까 데이터 구성.
enum DemoScenario {

    /// 여덟 개. page control의 5칸 모양을 확인한다.
    case eight

    /// 여러 개.
    case many

    /// 한 개.
    case single

    /// 없음.
    case empty

    /// 구성에 해당하는 살까말까.
    var posts: [ShouldIBuyPost] {
        switch self {
        case .eight:
            SampleData.eightPosts
        case .many:
            SampleData.posts
        case .single:
            Array(SampleData.posts.prefix(1))
        case .empty:
            []
        }
    }
}

// MARK: - CaseIterable

extension DemoScenario: CaseIterable {}
