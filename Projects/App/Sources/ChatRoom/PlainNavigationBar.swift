import SwiftUI

import DesignSystem

// MARK: - PlainHeader

/// 글래스 없는 상단 바. 피그마대로 44pt 버튼을 간격 없이 붙이고 화면 끝에서 4pt 띄운다.
/// 시스템 툴바는 버튼 간격과 끝 여백을 줄일 수 없어 직접 그린다.
/// 밀어서 뒤로 가기는 GroupHomeFeature의 `UINavigationController` 확장이 살린다.
struct PlainHeader<Title: View, Actions: View>: View {

    /// 제목 자리.
    @ViewBuilder let title: Title

    /// 오른쪽 버튼들.
    @ViewBuilder let actions: Actions

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 0) {
            PlainHeaderButton {
                self.dismiss()
            } label: {
                IconView(.chevronLeft, size: .s24)
            }
            self.title
                .lineLimit(1)
            Spacer(minLength: 8)
            self.actions
        }
        .foregroundStyle(.textIconPrimaryBk)
        .padding(.horizontal, .s4)
        .frame(height: 54)
        .background(.bgPrimary)
    }
}

// MARK: - PlainHeaderButton

/// 상단 바의 44pt 버튼.
struct PlainHeaderButton<Label: View>: View {

    /// 눌렀을 때.
    let action: () -> Void

    /// 아이콘.
    @ViewBuilder let label: Label

    var body: some View {
        Button(action: self.action) {
            self.label
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - View + plainHeader

extension View {

    /// 시스템 네비게이션 바를 숨기고 직접 그린 상단 바를 단다.
    func plainHeader<Title: View, Actions: View>(
        @ViewBuilder title: () -> Title,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) -> some View {
        let header = PlainHeader(title: title, actions: actions)
        return self
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) { header }
    }

    /// 제목 글자 하나짜리 상단 바.
    func plainNavigationBar(title: String) -> some View {
        self.plainHeader {
            Text(title)
                .typography(.body2, weight: .semibold)
        }
    }
}
