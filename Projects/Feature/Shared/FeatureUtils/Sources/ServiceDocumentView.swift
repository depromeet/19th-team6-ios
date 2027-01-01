import SwiftUI

import DesignSystem

// MARK: - ServiceDocument

/// 서비스가 공개하는 문서다. 회원가입과 마이에서 같은 전문을 보여 준다.
public enum ServiceDocument: Identifiable {

    /// 서비스 이용약관.
    case terms
    /// 개인정보 처리방침.
    case privacy

    /// 문구가 바뀌어도 문서의 구분은 유지한다.
    public var id: Self { self }

    /// 상단에 표시할 문서 이름이다.
    public var title: String { self == .terms ? "서비스 이용약관" : "개인정보 처리방침" }
}

// MARK: - ServiceDocumentView

/// 선택한 문서의 시행일과 조항을 표시한다. 상단 제목과 닫기 버튼은 부르는 쪽이 붙인다.
///
/// ```swift
/// ServiceDocumentView(document: .terms)
/// ```
public struct ServiceDocumentView: View {

    /// 열람 중인 문서다.
    private let document: ServiceDocument

    /// 보여 줄 문서를 받는다.
    public init(document: ServiceDocument) {
        self.document = document
    }

    /// 조항이 긴 경우 본문만 스크롤한다.
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .s16) {
                VStack(alignment: .leading, spacing: .s4) {
                    Text(self.document == .terms ? "이용약관" : "처리방침").typography(.body1, weight: .semibold)
                    Text("시행일 2026년 12월 1일").typography(.caption1, weight: .regular).foregroundStyle(.textIconTertiary)
                }
                DashedDivider(style: .dashed).padding(.top, .s16)
                switch self.document {
                case .terms:
                    self.article("제1조 (약관이 하는 일)", "사고뭉치를 쓰면서 서로 지켜야 할 약속을 담았어요. 가입할 때 동의하면 그때부터 적용돼요.")
                    self.article("제2조 (가입과 이름)", "만 14세 이상이면 카카오나 Apple 계정으로 가입할 수 있어요. 이름은 한글, 영어, 숫자로 10자까지 쓸 수 있어요.")
                    self.article("제3조 (쓸 수 있는 기능)", "사고뭉치는 로그인하면 쓸 수 있어요. 가계부, 그룹, 커뮤니티 기능을 제공해요.")
                    self.article("제4조 (내가 남긴 글)", "살까말까, 댓글, 커뮤니티 글은 쓴 사람의 것이에요. 다른 사람을 불편하게 하는 글은 가려질 수 있어요.")
                    self.article(
                        "제5조 (하면 안 되는 일)",
                        "부적절한 콘텐츠와 남을 괴롭히는 사용자는 무관용 원칙에 따라 절대 허용하지 않아요. 남의 이름이나 계정을 쓰거나, 광고와 욕설을 올리면 글이 지워지고 이용이 제한될 수 있어요."
                    )
                    self.article("제6조 (탈퇴)", "마이 > 탈퇴하기에서 언제든 그만둘 수 있어요. 탈퇴하면 기록과 올린 글, 채팅은 삭제되고 되돌릴 수 없어요.")
                case .privacy:
                    self.article(
                        "제1조 (모으는 정보)",
                        "사고뭉치는 회원가입과 서비스 이용을 위해 이름, 가계부 기록, 살까말까 투표 내용을 모아요. 커뮤니티 글은 닉네임으로만 보여요."
                    )
                    self.article(
                        "제2조 (쓰는 곳)",
                        "모은 정보는 가계부 통계, 그룹 기능, 알림 발송, 이벤트 안내(동의한 경우), 서비스 개선에만 써요. 광고 목적으로 외부에 넘기지 않아요."
                    )
                    self.article("제3조 (보관 기간)", "탈퇴하면 개인 정보는 바로 지워요. 다만 법에서 정한 기록은 정해진 기간 동안 따로 보관해요.")
                    self.article("제4조 (내 권리)", "언제든 내 정보를 보거나 고치거나 지워달라고 할 수 있어요. 마이 > 의견 보내기로 요청해주세요.")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.s16)
        }
        .background(Color.bgWt.ignoresSafeArea())
    }

    /// 조항 제목과 내용을 같은 간격으로 묶는다.
    private func article(_ title: String, _ content: String) -> some View {
        VStack(alignment: .leading, spacing: .s4) {
            Text(title).typography(.body3, weight: .semibold)
            Text(content).typography(.caption1, weight: .regular).foregroundStyle(.textIconSecondary)
        }
    }
}

#Preview {
    ServiceDocumentView(document: .terms)
}
