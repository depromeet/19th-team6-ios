import Combine
import SwiftUI

import GroupDataProvider
import GroupDomain
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyCreateFeature

// MARK: - ShouldIBuyCreateFeatureDemoApp

/// 서버 없이 단일 상품 투표를 등록해 보는 데모다.
@main
struct ShouldIBuyCreateFeatureDemoApp: App {

    /// 등록한 글을 유지하는 저장소다.
    private let repository: DemoRepository
    /// 작성 화면과 저장소가 같은 그룹 목록을 사용한다.
    private let groups: InMemoryGroupRepository

    /// 앱과 동일하게 그룹 저장소를 한 번만 만든다.
    init() {
        let groups = InMemoryGroupRepository()
        self.groups = groups
        self.repository = DemoRepository()
    }

    /// 화면을 닫으면 새 글을 시작할 수 있다.
    @State private var composer: ShouldIBuyViewModel?
    /// 등록 결과를 확인할 수 있는 제목이다.
    @State private var title = ""

    /// 실제 앱과 같은 구현을 주입한다.
    var body: some Scene {
        WindowGroup {
            VStack {
                Text(self.title)
                Button("뭐살까 작성하기") { self.startWriting(comparison: true) }
                Button("살까말까 작성하기") {
                    self.startWriting()
                }
            }.onAppear {
                if self.title.isEmpty && self.composer == nil {
                    self.startWriting()
                }
            }.onReceive(self.repository.posts.summariesPublisher().receive(on: RunLoop.main)) { summaries in
                self.title = summaries.first?.shouldIBuy.title ?? ""
            }.fullScreenCover(item: self.$composer) { model in
                ShouldIBuyCreateView(viewModel: model)
                    .id(model.id)
            }
        }
    }

    /// 새 작성 상태를 만들고 등록 저장소는 유지한다.
    private func startWriting(comparison: Bool = false) {
        self.composer = ShouldIBuyViewModel(
            comparison: comparison,
            fetchMyGroupsUseCase: FetchMyGroupsUseCaseImpl(repository: self.groups),
            createShouldIBuyUseCase: CreateShouldIBuyUseCaseImpl(repository: self.repository),
            fetchPreviewUseCase: FetchProductPreviewUseCaseImpl(repository: LinkPresentationPreviewRepository())
        )
    }
}

// MARK: - DemoRepository

private struct DemoRepository: VoteCreationRepository {

    let source = MockShouldIBuyDataSource(summaries: [])
    let posts: PublishingShouldIBuyRepository

    init() {
        self.posts = PublishingShouldIBuyRepository(dataSource: self.source)
    }

    func create(_ submission: VoteSubmission) async throws {
        _ = await self.source.create(submission)
        try await self.posts.loadSummaries()
    }
}
