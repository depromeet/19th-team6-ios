import SwiftUI

import DesignSystem

// MARK: - LoginButtons

/// 소셜 로그인과 비회원 진입 버튼을 배치한다.
struct LoginButtons: View {

    /// 일러스트 하단을 맞추기 위해 버튼 묶음의 높이를 제공한다.
    static let height = Layout.socialHeight * 2 + Space.s12.rawValue + Space.s16.rawValue + Layout.guestHeight

    /// 비회원으로 시작한다.
    let onGuest: () -> Void

    /// 로그인 방식별 버튼을 표시한다.
    var body: some View {
        VStack(spacing: .s16) {
            VStack(spacing: .s12) {
                self.socialButton("카카오로 시작하기", icon: .kakao, background: Layout.kakao)
                    .foregroundStyle(Layout.kakaoText)
                self.socialButton("Apple로 시작하기", icon: .apple, background: .bgBk)
                    .foregroundStyle(Color.textIconPrimaryWt)
            }
            self.guestButton
        }
    }

    /// 비회원으로 앱에 진입한다.
    private var guestButton: some View {
        Button(action: self.onGuest) {
            Text("로그인 없이 시작하기")
                .typography(.caption1, weight: .semibold)
                .underline()
                .foregroundStyle(Color.textIconSecondary)
                .padding(.horizontal, Layout.guestInset)
                .frame(height: Layout.guestHeight)
                .contentShape(Capsule())
        }
        .buttonStyle(.dsPlain)
    }

    /// 소셜 로그인 연동 전까지 눌림 효과만 표시한다.
    private func socialButton(_ title: String, icon: Icon, background: Color) -> some View {
        Button {
            // TODO: 제공자별 로그인 요청을 연결한다.
        } label: {
            HStack(spacing: .s8) {
                IconView(icon, size: .s20)
                Text(title).typography(.body2, weight: .semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: Layout.socialHeight)
            .background(background, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.dsPlain)
    }
}

// MARK: - Layout

/// 로그인 버튼 시안의 크기와 브랜드 색상이다.
private enum Layout {

    static let socialHeight: CGFloat = 56
    static let guestHeight: CGFloat = 32
    static let guestInset: CGFloat = 10

    static let kakao = Color(red: 254 / 255, green: 229 / 255, blue: 0)
    static let kakaoText = Color.black.opacity(0.85)
}
