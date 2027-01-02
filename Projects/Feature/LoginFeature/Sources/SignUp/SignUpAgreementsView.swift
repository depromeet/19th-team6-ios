import SwiftUI

import DesignSystem
import FeatureUtils
import UserDomain

// MARK: - SignUpAgreementsView

/// 필수 동의와 선택 동의를 구분하고 문서는 따로 연다.
struct SignUpAgreementsView: View {

    /// 현재 가입 시도에서 선택한 항목을 관리한다.
    let viewModel: SignUpViewModel
    /// 전문을 읽는 동안에도 기존 선택은 그대로 둔다.
    @Binding var document: ServiceDocument.Kind?

    /// 전체 동의 아래에 항목별 동의와 처리방침 링크를 배치한다.
    var body: some View {
        VStack(spacing: .s8) {
            Toggle(isOn: Binding(get: { self.viewModel.draft.agreesToAll }, set: { self.viewModel.agreeToAll($0) })) {
                Text("모두 동의할게요").typography(.body3, weight: .semibold).frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: Layout.allHeight)
            .padding(.horizontal, .s16)
            .background {
                // 글자 밖의 여백을 눌러도 전체 동의가 바뀐다.
                RoundedRectangle(cornerRadius: Radius.r12.rawValue)
                    .fill(Color.bgSecondary)
                    .onTapGesture { self.viewModel.agreeToAll(!self.viewModel.draft.agreesToAll) }
            }
            self.row(.age, "(필수) 만 14세 이상이에요")
            self.row(.terms, "(필수) 서비스 이용약관")
            self.row(.marketing, "(선택) 이벤트 알림 받기")
            Divider().padding(.horizontal, .s16)
            Button {
                self.document = .privacy
            } label: {
                HStack {
                    Text(ServiceDocument.Kind.privacy.title).typography(.body3, weight: .semibold)
                    Spacer()
                    self.chevron
                }
                .padding(.leading, .s16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.dsPlain)
        }
        .toggleStyle(.dsCheckBox)
    }

    /// 약관 화살표를 눌러도 동의는 바뀌지 않는다.
    private func row(_ item: SignUpConsent, _ title: String) -> some View {
        HStack(spacing: .s4) {
            Toggle(isOn: Binding(
                get: { self.viewModel.draft.consents.contains(item) },
                set: { self.viewModel.setConsent(item, enabled: $0) }
            )) {
                Text(title).typography(.body3, weight: .semibold).frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: Layout.rowHeight)
            }
            if item == .terms {
                Button { self.document = .terms } label: { self.chevron }
                    .buttonStyle(.dsPlain)
                    .accessibilityLabel("서비스 이용약관 전문 보기")
            }
        }
        .padding(.leading, .s16)
    }

    /// 아이콘 주변까지 누를 수 있게 한다.
    private var chevron: some View {
        IconView(.chevronRight, size: .s20).foregroundStyle(.textIconTertiary)
            .frame(width: Layout.linkWidth, height: Layout.rowHeight).contentShape(Rectangle())
    }
}

// MARK: - Layout

/// 동의 행과 문서 버튼의 터치 영역이다.
private enum Layout {

    static let allHeight: CGFloat = 56
    static let rowHeight: CGFloat = 48
    static let linkWidth: CGFloat = 52
}
