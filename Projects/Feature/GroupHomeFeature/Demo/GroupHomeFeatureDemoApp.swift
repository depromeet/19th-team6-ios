import GroupHomeFeature
import SwiftUI

/// 그룹 홈 기능만 더미 데이터로 실행하는 데모 앱.
@main
struct GroupHomeFeatureDemoApp: App {

    /// 데모 화면의 상태. 앱이 살아 있는 동안 보관한다.
    private let model = GroupHomeDemoModel()

    /// 앱의 화면 구성.
    var body: some Scene {
        WindowGroup {
            GroupHomeDemoView(model: self.model)
        }
    }
}
