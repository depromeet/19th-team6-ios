import Observation

import FeatureUtils
import UserDomain

// MARK: - MyPageViewModel

/// 마이 홈의 상태. 프로필 카드에 보일 내 프로필을 든다.
@MainActor
@Observable
public final class MyPageViewModel {

    // TODO: 프로필 수정을 만들면(#101) 바꾼 값이 바로 보이도록 구독으로 바꾸기
    /// 내 프로필을 어디까지 불러왔는지. 아직 조회한 적 없으면 `nil`이다.
    private(set) var profileState: LoadState<UserProfile>?

    /// 내 프로필을 가져오는 곳.
    @ObservationIgnored private let fetchMyProfileUseCase: any FetchMyProfileUseCase

    /// 마이 홈의 상태를 만든다.
    public init(fetchMyProfileUseCase: any FetchMyProfileUseCase) {
        self.fetchMyProfileUseCase = fetchMyProfileUseCase
    }
}

// MARK: - 불러오기

extension MyPageViewModel {

    /// 프로필을 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 화면이 나타날 때와, 실패한 카드를 누를 때 뷰가 부른다.
    func loadIfNeeded() async {
        switch self.profileState {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.profileState = .loading
        do {
            let profile = try await self.fetchMyProfileUseCase.execute()
            self.profileState?.receive(profile)
        } catch {
            self.profileState?.fail()
        }
    }
}
