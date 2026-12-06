import GroupHomeFeature
import Observation
import ShouldIBuyData
import ShouldIBuyDomain

/// 데모 화면의 더미 데이터 구성과 그에 맞는 ViewModel을 보관한다.
@Observable
final class GroupHomeDemoModel {

    /// 지금 보여 주는 더미 데이터 구성. 바꾸면 ViewModel을 새로 만든다.
    var scenario = DemoScenario.many {
        didSet {
            self.viewModel = Self.makeViewModel(posts: self.scenario.posts)
        }
    }

    /// 지금 구성의 그룹 홈 ViewModel.
    private(set) var viewModel = GroupHomeDemoModel.makeViewModel(posts: DemoScenario.many.posts)

    /// 더미 그룹과 주어진 글로 그룹 홈 ViewModel을 만든다.
    /// 글은 메모리 저장소에 넣고, 가져오기 · 투표 · 취소 UseCase가 그 저장소를 같이 쓴다.
    static func makeViewModel(posts: [ShouldIBuyPost]) -> GroupHomeViewModel {
        let repository = InMemoryShouldIBuyPostRepository(posts: posts)
        return GroupHomeViewModel(
            fetchMyGroupsUseCase: StubFetchMyGroupsUseCase(groups: SampleData.groups),
            fetchVotingPostsUseCase: FetchVotingPostsUseCaseImpl(repository: repository),
            voteUseCase: VoteUseCaseImpl(repository: repository),
            cancelVoteUseCase: CancelVoteUseCaseImpl(repository: repository)
        )
    }
}
