import SwiftUI

import DesignSystem
import FeatureUtils
import UserDomain

// MARK: - ServiceDocument.Kind

extension ServiceDocument.Kind {

    /// 문서를 불러오기 전에도 목록과 상단에 보여 줄 이름이다.
    var title: String {
        switch self {
        case .terms: "서비스 이용약관"
        case .privacy: "개인정보 처리방침"
        }
    }

    /// 본문 맨 위에 보여 줄 짧은 이름이다.
    var heading: String {
        switch self {
        case .terms: "이용약관"
        case .privacy: "처리방침"
        }
    }
}

// MARK: - SignUpDocumentView

/// 약관 동의에서 선택한 문서의 전문을 보여 준다.
struct SignUpDocumentView: View {

    /// 열람 중인 문서의 종류다.
    let kind: ServiceDocument.Kind
    /// 문서를 불러온 상태다.
    let state: LoadState<ServiceDocument>
    /// "다시 시도"를 누르면 부른다.
    let onRetry: () -> Void

    /// 불러온 상태에 따라 안내나 전문을 보여 준다.
    var body: some View {
        Group {
            switch self.state {
            case .loading:
                LoadingNotice()
            case let .loaded(document):
                DocumentView(heading: self.kind.heading, effectiveDate: document.effectiveDate) {
                    ForEach(Array(document.articles.enumerated()), id: \.offset) { _, article in
                        DocumentArticleView(title: article.title, content: article.content)
                    }
                }
            case .failed:
                LoadFailureNotice(message: "내용을 불러오지 못했어요", onRetry: self.onRetry)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.bgWt)
    }
}
