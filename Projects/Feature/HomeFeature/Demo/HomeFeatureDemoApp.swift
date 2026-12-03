import GreetingDomain
import HomeFeature
import SwiftUI

/// 홈 기능만 가짜 데이터로 실행하는 데모 앱.
@main
struct HomeFeatureDemoApp: App {

    var body: some Scene {
        WindowGroup {
            HomeView(fetcher: SampleGreetingFetcher())
        }
    }
}
