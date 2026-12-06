import SwiftUI

import ShouldIBuyData
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - ContentView

/// 앱 루트에서 기능 화면과 의존성을 조립합니다.
struct ContentView {

    /// 살까말까 등록 유스케이스입니다.
    private let createShouldIBuySubmission: any CreateShouldIBuySubmissionUseCase

    /// 그룹 기능 연동 전 공개범위를 확인할 수 있는 샘플 그룹입니다.
    private let shouldIBuyGroups = [
        ShouldIBuy.Group(id: "savings", name: "우리의 절약방", members: "서연, 태훈, 윤재"),
        ShouldIBuy.Group(
            id: "independent",
            name: "자취생 모임",
            members: "태훈, 지환, 대훈 외 2명"
        ),
        ShouldIBuy.Group(id: "dpm", name: "디프만", members: "주열, 휘주, 서연 외 4명")
    ]

    /// 앱에서 조립한 등록 유스케이스을 전달받습니다.
    init(createShouldIBuySubmission: any CreateShouldIBuySubmissionUseCase) {
        self.createShouldIBuySubmission = createShouldIBuySubmission
    }
}

// MARK: - View

extension ContentView: View {

    /// 앱을 실행하면 투표 작성 화면을 엽니다.
    var body: some View {
        NavigationStack {
            ShouldIBuyComposeView(
                createSubmission: self.createShouldIBuySubmission,
                groups: self.shouldIBuyGroups,
                authorName: "홍길동",
                authorImageName: "ShouldIBuySampleAuthor",
                groupImageNames: [
                    "savings": "ShouldIBuyGroupSavings",
                    "independent": "ShouldIBuyGroupIndependent",
                    "dpm": "ShouldIBuyGroupDPM"
                ]
            )
        }
    }
}
