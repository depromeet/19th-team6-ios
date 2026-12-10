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

// MARK: - PlainNavigationBar

/// 글래스 없는 뒤로 버튼과 제목을 단다. 시스템 뒤로 버튼은 글래스를 끌 수 없어 직접 그린다.
/// 밀어서 뒤로 가기는 GroupHomeFeature의 `UINavigationController` 확장이 살린다.
private struct PlainNavigationBar: ViewModifier {

    /// 제목.
    let title: String

    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: .s8) {
                        Button {
                            self.dismiss()
                        } label: {
                            IconView(.chevronLeft, size: .s24)
                                .foregroundStyle(.textIconPrimaryBk)
                        }
                        Text(self.title)
                            .typography(.body2, weight: .semibold)
                            .foregroundStyle(.textIconPrimaryBk)
                    }
                    .fixedSize()
                }
                .plainChatToolbarBackground()
            }
    }
}

extension View {

    /// 글래스 없는 뒤로 버튼과 제목을 단다.
    func plainNavigationBar(title: String) -> some View {
        modifier(PlainNavigationBar(title: title))
    }
}
