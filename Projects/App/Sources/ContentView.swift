import SwiftUI

import GreetingData
import GreetingDomain
import HomeFeature

/// 앱의 루트 화면. 기능 화면을 조립하고, 필요한 구현을 만들어 넣어 준다.
struct ContentView: View {

    /// 홈 화면에 넣어 줄 인사말 구현.
    private let greetingFetcher: any GreetingFetching = LocalGreetingFetcher()

    var body: some View {
        HomeView(fetcher: self.greetingFetcher)
    }
}

#Preview {
    ContentView()
}
