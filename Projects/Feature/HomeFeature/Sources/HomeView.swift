import SwiftUI

import GreetingDomain

/// 앱의 첫 화면. 인사말이 어디서 오는지는 `GreetingFetching`으로만 안다.
public struct HomeView: View {

    /// 인사말을 가져올 대상.
    private let fetcher: any GreetingFetching

    /// 화면에 보여 줄 인사말.
    @State private var greeting = ""

    public init(fetcher: any GreetingFetching) {
        self.fetcher = fetcher
    }

    public var body: some View {
        Text(self.greeting)
            .font(.title3)
            .padding()
            .task {
                self.greeting = (try? await self.fetcher.fetchGreeting()) ?? "불러오지 못했어요."
            }
    }
}
