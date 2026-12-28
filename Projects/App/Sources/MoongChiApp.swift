import SwiftUI

import GroupDomain
import GroupHomeFeature
import LedgerFeature
import ShouldIBuyCreateFeature

@main
struct MoongChiApp: App {

    /// 작성할 때마다 빈 화면 상태를 만든다.
    private let makeComposer: () -> ShouldIBuyViewModel

    /// 가계부 홈 상태.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel

    /// 채팅방 생성 시 호출한다.
    let createGroupUseCase: any CreateGroupUseCase

    /// 초대코드로 가입할 때 호출한다.
    let joinGroupUseCase: any JoinGroupUseCase

    /// 그룹 홈 상태.
    @State private var groupHomeViewModel: GroupHomeViewModel

    /// 의존성을 등록하고 첫 화면 상태를 꺼낸다.
    init() {
        let container = DIContainer()
        container.registerAppDependencies()
        self.makeComposer = { container.resolve(ShouldIBuyViewModel.self) }

        self.createGroupUseCase = container.resolve((any CreateGroupUseCase).self)
        self.joinGroupUseCase = container.resolve((any JoinGroupUseCase).self)
        self._ledgerHomeViewModel = State(initialValue: container.resolve(LedgerHomeViewModel.self))
        self._groupHomeViewModel = State(initialValue: container.resolve(GroupHomeViewModel.self))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                ledgerHomeViewModel: self.ledgerHomeViewModel,
                createGroupUseCase: self.createGroupUseCase,
                joinGroupUseCase: self.joinGroupUseCase,
                groupHomeViewModel: self.groupHomeViewModel, makeComposer: self.makeComposer
            )
        }
    }
}
