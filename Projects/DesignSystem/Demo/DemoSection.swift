import SwiftUI

import DesignSystem

// MARK: - DemoSection

/// 데모 화면의 묶음 제목과 내용.
struct DemoSection<Content: View>: View {

    /// 묶음 제목.
    let title: String

    /// 묶음 내용.
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            Text(self.title)
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconSecondary)
            self.content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - DemoPage

/// 데모 화면 공통 틀. 세로로 스크롤한다.
struct DemoPage<Content: View>: View {

    /// 화면 내용.
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s32) {
                self.content()
            }
            .padding(Space.s20)
        }
        .background(.bgWt)
    }
}

#Preview {
    DemoPage {
        DemoSection(title: "묶음") {
            Text("내용")
        }
    }
}
