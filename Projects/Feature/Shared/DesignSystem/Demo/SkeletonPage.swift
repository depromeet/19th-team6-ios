import SwiftUI

import DesignSystem

// MARK: - SkeletonPage

/// 불러오는 동안의 자리 표시. 같은 뷰의 원래 모습과 나란히 본다.
struct SkeletonPage: View {

    /// 뷰 본문.
    var body: some View {
        DemoPage {
            DemoSection(title: "자리 표시") {
                self.sample
                    .skeleton()
            }
            DemoSection(title: "원래 모습") {
                self.sample
            }
        }
    }

    /// 프로필, 글, 사진이 있는 예시 뷰.
    private var sample: some View {
        VStack(alignment: .leading, spacing: .s16) {
            HStack(spacing: .s12) {
                Avatar(url: nil, size: .s40)
                VStack(alignment: .leading, spacing: 0) {
                    Text("뭉치")
                        .typography(.body3, weight: .semibold)
                    Text("3시간 남음")
                        .typography(.caption1)
                }
            }
            Text("통학용 헤드폰 이거 질러도 돼? 노이즈 캔슬링이 필요하긴 한데 고민이야.")
                .typography(.body3)
            RemoteImageView(url: nil)
                .frame(width: 200, height: 200)
                .clipShape(.rect(cornerRadius: .r12))
        }
        .foregroundStyle(.textIconPrimaryBk)
    }
}

#Preview("SkeletonPage") {
    NavigationStack {
        SkeletonPage()
    }
}
