import SwiftUI

import ShouldIBuyData
import ShouldIBuyDomain

@main
struct MoongChiApp {

    /// 앱을 실행하는 동안 등록한 투표를 보관합니다.
    private let shouldIBuyRepository = InMemoryShouldIBuySubmissionRepository()
}

extension MoongChiApp: App {

    /// 같은 인메모리 저장소를 모든 앱 화면에 전달합니다.
    var body: some Scene {
        WindowGroup {
            ContentView(
                createShouldIBuySubmission: CreateShouldIBuySubmissionUseCaseImpl(
                    repository: self.shouldIBuyRepository
                )
            )
        }
    }
}
