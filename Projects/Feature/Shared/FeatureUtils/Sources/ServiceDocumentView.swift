import SwiftUI

import DesignSystem
import UserDomain

// MARK: - ServiceDocument.Kind

public extension ServiceDocument.Kind {

    /// 문서를 불러오기 전에도 목록과 상단에 보여 줄 이름이다.
    var title: String {
        switch self {
        case .terms: "서비스 이용약관"
        case .privacy: "개인정보 처리방침"
        }
    }
}

// MARK: - ServiceDocumentView

/// 문서의 시행일과 조항을 표시한다. 조회와 상단 제목, 닫기 버튼은 부르는 쪽이 맡는다.
///
/// ```swift
/// ServiceDocumentView(kind: .terms, state: state) { retry() }
/// ```
public struct ServiceDocumentView: View {

    /// 열람 중인 문서의 종류다.
    private let kind: ServiceDocument.Kind

    /// 문서를 불러온 상태다.
    private let state: LoadState<ServiceDocument>

    /// "다시 시도"를 누르면 부른다.
    private let onRetry: () -> Void

    /// 보여 줄 문서와 다시 불러올 방법을 받는다.
    public init(kind: ServiceDocument.Kind, state: LoadState<ServiceDocument>, onRetry: @escaping () -> Void) {
        self.kind = kind
        self.state = state
        self.onRetry = onRetry
    }

    /// 조항이 긴 경우 본문만 스크롤한다.
    public var body: some View {
        ScrollView {
            switch self.state {
            case .loading:
                LoadingNotice()
            case let .loaded(document):
                self.content(document)
            case .failed:
                LoadFailureNotice(message: "내용을 불러오지 못했어요", onRetry: self.onRetry)
            }
        }
        .background(Color.bgWt.ignoresSafeArea())
    }

    /// 시행일 아래에 조항을 순서대로 쌓는다.
    private func content(_ document: ServiceDocument) -> some View {
        VStack(alignment: .leading, spacing: .s16) {
            VStack(alignment: .leading, spacing: .s4) {
                Text(self.kind == .terms ? "이용약관" : "처리방침").typography(.body1, weight: .semibold)
                Text("시행일 \(self.dateText(document.effectiveDate))")
                    .typography(.caption1, weight: .regular)
                    .foregroundStyle(.textIconTertiary)
            }
            DashedDivider(style: .dashed).padding(.top, .s16)
            ForEach(Array(document.articles.enumerated()), id: \.offset) { _, article in
                self.article(article)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.s16)
    }

    /// 조항 제목과 내용을 같은 간격으로 묶는다.
    private func article(_ article: ServiceDocument.Article) -> some View {
        VStack(alignment: .leading, spacing: .s4) {
            Text(article.title).typography(.body3, weight: .semibold)
            Text(article.content).typography(.caption1, weight: .regular).foregroundStyle(.textIconSecondary)
        }
    }

    /// 기기 달력과 관계없이 서기로 보여 준다. 예: 2026년 12월 1일
    private func dateText(_ date: Date) -> String {
        date.formatted(.verbatim(
            "\(year: .defaultDigits)년 \(month: .defaultDigits)월 \(day: .defaultDigits)일",
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        ))
    }
}

#Preview {
    ServiceDocumentView(
        kind: .terms,
        state: .loaded(ServiceDocument(
            title: "서비스 이용약관",
            effectiveDate: .now,
            articles: [.init(title: "제1조 (목적)", content: "서비스의 이용 조건을 정해요.")]
        ))
    ) {}
}
