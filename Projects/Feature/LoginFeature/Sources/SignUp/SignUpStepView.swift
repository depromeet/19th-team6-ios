import SwiftUI

import DesignSystem

// MARK: - SignUpStepView

/// 약관 동의와 이름 입력이 같이 쓰는 틀. 상단 바와 제목, 하단 "다음" 버튼과 그 위의 토스트 자리를 맞춘다.
struct SignUpStepView<Content: View>: View {

    /// 상단 바의 제목이다.
    let title: String
    /// 본문 맨 위의 안내 문구다.
    let headline: String
    /// 안내 문구 옆에 그릴 뭉치다.
    let character: CharacterPose
    /// 안내 문구와 내용 사이의 간격이다.
    let spacing: Space
    /// 하단 버튼 아래의 여백이다.
    let buttonBottom: Space
    /// 제출하는 중처럼 뒤로 갈 수 없을 때 `true`다.
    var isBackDisabled = false
    /// "다음"을 누를 수 있는지 나타낸다.
    let canAdvance: Bool
    /// 이 화면에서 띄울 토스트다.
    @Binding var toasts: [ToastItem]
    /// "다음"을 눌렀을 때 할 일이다.
    let onNext: () -> Void
    /// 안내 문구 아래에 둘 내용이다.
    @ViewBuilder let content: Content

    /// 뒤로 가기는 항상 이전 화면으로 돌아간다.
    @Environment(\.dismiss) private var dismiss
    /// 가입 완료 전환에서 버튼을 본문과 따로 움직인다.
    @Environment(\.signUpMotion) private var motion

    /// 내용이 길면 본문만 스크롤하고, 키보드가 올라오면 하단 버튼도 함께 이동한다.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: self.spacing) {
                HStack(spacing: .s16) {
                    Text(self.headline)
                        .typography(.title3, weight: .semibold)
                        .accessibilityAddTraits(.isHeader)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(character: self.character).resizable()
                        .frame(width: Layout.character, height: Layout.character).accessibilityHidden(true)
                }
                self.content
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            self.nextButton
        }
        .background(Color.bgPrimary)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            BackTitleToolbarItem(title: self.title, isBackDisabled: self.isBackDisabled) { self.dismiss() }
        }
        // 가려진 동안 멈춰 있던 토스트가 돌아왔을 때 다시 뜨지 않게 비운다.
        .onDisappear { self.toasts.removeAll() }
    }

    /// 단계별 조건을 채워야 눌리는 하단 버튼이다. 토스트를 이 버튼 바로 위에 띄운다.
    private var nextButton: some View {
        Button("다음", action: self.onNext)
            .buttonStyle(.ds(.primary))
            .disabled(!self.canAdvance)
            .overlay(alignment: .top) {
                Color.clear.frame(height: 0)
                    .toastStack(self.$toasts, bottomSpacing: .s8)
                    .allowsHitTesting(false)
            }
            .frame(maxWidth: LoginButtons.maxWidth)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, .s16)
            .padding(.top, .s16)
            .padding(.bottom, self.buttonBottom)
            .background(Color.bgPrimary)
            .offset(y: Layout.buttonLag * self.motion.travel)
            .opacity(self.motion.nextOpacity)
    }
}

// MARK: - Layout

/// 시안의 캐릭터 크기와, 완료 전환에서 버튼이 본문보다 덜 내려가는 거리다.
private enum Layout {

    static let character: CGFloat = 72
    static let buttonLag: CGFloat = -430
}
