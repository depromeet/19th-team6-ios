import SwiftUI

import DesignSystem

// MARK: - 툴바 리퀴드 글래스 끄기

extension ToolbarContent {

    /// iOS 26의 툴바 버튼 리퀴드 글래스 배경을 끈다. 그 전 버전은 그대로 둔다.
    @ToolbarContentBuilder
    func plainChatToolbarBackground() -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            self.sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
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
                .foregroundStyle(.textIconPrimaryBk)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - PlainNavigationBar

/// 시스템 네비게이션 바에 글래스 없는 뒤로 버튼·제목·오른쪽 버튼을 단다.
/// 시스템 뒤로 버튼은 글래스를 끌 수 없어 직접 그린다. 밀어서 뒤로 가기는 GroupHomeFeature의 `UINavigationController` 확장이 살린다.
/// 오른쪽 버튼은 `ToolbarItem` 하나에 간격 없이 묶는다. 따로 두면 시스템이 버튼 사이를 벌린다.
private struct PlainNavigationBar<Title: View, Actions: View>: ViewModifier {

    /// 제목 자리.
    let title: Title

    /// 오른쪽 버튼들.
    let actions: Actions

    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: .s4) {
                        Button {
                            self.dismiss()
                        } label: {
                            IconView(.chevronLeft, size: .s24)
                                .foregroundStyle(.textIconPrimaryBk)
                        }
                        .padding(.trailing, .s4)
                        self.title
                            .lineLimit(1)
                    }
                    .fixedSize()
                }
                .plainChatToolbarBackground()
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 0) {
                        self.actions
                    }
                }
                .plainChatToolbarBackground()
            }
    }
}

extension View {

    /// 글래스 없는 뒤로 버튼, 제목, 간격 없이 붙인 오른쪽 버튼을 단다.
    func plainHeader<Title: View, Actions: View>(
        @ViewBuilder title: () -> Title,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) -> some View {
        modifier(PlainNavigationBar(title: title(), actions: actions()))
    }

    /// 제목 글자 하나짜리 상단 바.
    func plainNavigationBar(title: String) -> some View {
        self.plainHeader {
            Text(title)
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
        }
    }
}
