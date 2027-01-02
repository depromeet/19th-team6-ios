import Foundation

import UserDomain

// MARK: - MockServiceDocumentRepository

/// 데모에서 문서 화면을 확인한다. 시안의 문구를 그대로 돌려준다.
public struct MockServiceDocumentRepository: Sendable {

    /// 저장소를 만든다.
    public init() {}
}

// MARK: - ServiceDocumentRepository

extension MockServiceDocumentRepository: ServiceDocumentRepository {

    /// 종류에 맞는 샘플 문서를 돌려준다.
    public func fetchDocument(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument {
        switch kind {
        case .terms: .terms
        case .privacy: .privacy
        }
    }
}

// MARK: - 샘플

private extension ServiceDocument {

    /// 시안의 시행일인 2026년 12월 1일이다.
    static var sampleDate: Date {
        DateComponents(calendar: Calendar(identifier: .gregorian), year: 2026, month: 12, day: 1).date ?? .now
    }

    /// 시안의 서비스 이용약관이다.
    static var terms: ServiceDocument {
        ServiceDocument(
            title: "서비스 이용약관",
            effectiveDate: self.sampleDate,
            articles: [
                .init(
                    title: "제1조 (약관이 하는 일)",
                    content: "사고뭉치를 쓰면서 서로 지켜야 할 약속을 담았어요. 가입할 때 동의하면 그때부터 적용돼요."
                ),
                .init(
                    title: "제2조 (가입과 이름)",
                    content: "만 14세 이상이면 카카오나 Apple 계정으로 가입할 수 있어요. 이름은 한글, 영어, 숫자로 10자까지 쓸 수 있어요."
                ),
                .init(
                    title: "제3조 (쓸 수 있는 기능)",
                    content: "사고뭉치는 로그인하면 쓸 수 있어요. 가계부, 그룹, 커뮤니티 기능을 제공해요."
                ),
                .init(
                    title: "제4조 (내가 남긴 글)",
                    content: "살까말까, 댓글, 커뮤니티 글은 쓴 사람의 것이에요. 다른 사람을 불편하게 하는 글은 가려질 수 있어요."
                ),
                .init(
                    title: "제5조 (하면 안 되는 일)",
                    content: "부적절한 콘텐츠와 남을 괴롭히는 사용자는 무관용 원칙에 따라 절대 허용하지 않아요. 남의 이름이나 계정을 쓰거나, 광고와 욕설을 올리면 글이 지워지고 이용이 제한될 수 있어요."
                ),
                .init(
                    title: "제6조 (탈퇴)",
                    content: "마이 > 탈퇴하기에서 언제든 그만둘 수 있어요. 탈퇴하면 기록과 올린 글, 채팅은 삭제되고 되돌릴 수 없어요."
                )
            ]
        )
    }

    /// 시안의 개인정보 처리방침이다.
    static var privacy: ServiceDocument {
        ServiceDocument(
            title: "개인정보 처리방침",
            effectiveDate: self.sampleDate,
            articles: [
                .init(
                    title: "제1조 (모으는 정보)",
                    content: "사고뭉치는 회원가입과 서비스 이용을 위해 이름, 가계부 기록, 살까말까 투표 내용을 모아요. 커뮤니티 글은 닉네임으로만 보여요."
                ),
                .init(
                    title: "제2조 (쓰는 곳)",
                    content: "모은 정보는 가계부 통계, 그룹 기능, 알림 발송, 이벤트 안내(동의한 경우), 서비스 개선에만 써요. 광고 목적으로 외부에 넘기지 않아요."
                ),
                .init(
                    title: "제3조 (보관 기간)",
                    content: "탈퇴하면 개인 정보는 바로 지워요. 다만 법에서 정한 기록은 정해진 기간 동안 따로 보관해요."
                ),
                .init(
                    title: "제4조 (내 권리)",
                    content: "언제든 내 정보를 보거나 고치거나 지워달라고 할 수 있어요. 마이 > 의견 보내기로 요청해주세요."
                )
            ]
        )
    }
}
