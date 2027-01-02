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

    /// 한 번 받은 문서를 가입하는 동안 들고 있다.
    let viewModel: SignUpViewModel
    /// 열람 중인 문서의 종류다.
    let kind: ServiceDocument.Kind

    /// 약관 동의로 돌아간다.
    @Environment(\.dismiss) private var dismiss

    /// 문서를 열 때 전문을 불러온다. 한 번 받은 문서는 다시 열어도 바로 보인다.
    var body: some View {
        let state = self.viewModel.documentState(for: self.kind)
        self.content(state)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.bgWt)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                BackTitleToolbarItem(title: state.value?.title ?? self.kind.title) { self.dismiss() }
            }
            .task { await self.viewModel.loadDocument(self.kind) }
    }

    /// 불러온 상태에 따라 안내나 전문을 보여 준다.
    @ViewBuilder
    private func content(_ state: LoadState<ServiceDocument>) -> some View {
        switch state {
        case .loading:
            LoadingNotice()
        case let .loaded(document):
            DocumentView(heading: self.kind.heading, effectiveDate: document.effectiveDate) {
                ForEach(Array(document.articles.enumerated()), id: \.offset) { _, article in
                    DocumentArticleView(title: article.title, content: article.content)
                }
            }
        case .failed:
            LoadFailureNotice(message: "내용을 불러오지 못했어요") {
                Task { await self.viewModel.loadDocument(self.kind) }
            }
        }
    }
}
