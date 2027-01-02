import SwiftUI

import DesignSystem

// MARK: - DocumentView

/// 약관처럼 시행일이 있는 문서의 전문을 보여 준다. 회원가입과 마이가 같은 모양으로 쓴다.
/// 상단 바와 불러오는 동안의 안내는 부르는 쪽이 맡는다.
///
/// ```swift
/// DocumentView(heading: "이용약관", effectiveDate: date) {
///     DocumentArticleView(title: "제1조 (목적)", content: "서비스의 이용 조건을 정해요.")
/// }
/// ```
public struct DocumentView<Articles: View>: View {

    /// 본문 맨 위에 보여 줄 문서 이름.
    private let heading: String

    /// 이 내용이 적용되기 시작한 날짜.
    private let effectiveDate: Date

    /// 순서대로 쌓을 조항.
    private let articles: Articles

    /// 문서 이름과 시행일, 조항을 받는다.
    public init(heading: String, effectiveDate: Date, @ViewBuilder articles: () -> Articles) {
        self.heading = heading
        self.effectiveDate = effectiveDate
        self.articles = articles()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .s16) {
                VStack(alignment: .leading, spacing: .s4) {
                    Text(self.heading).typography(.body1, weight: .semibold)
                    Text("시행일 \(self.dateText)")
                        .typography(.caption1, weight: .regular)
                        .foregroundStyle(.textIconTertiary)
                }
                DashedDivider(style: .dashed).padding(.top, .s16)
                self.articles
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.s16)
        }
    }

    /// 기기 달력과 관계없이 서기로 보여 준다. 예: 2026년 12월 1일
    private var dateText: String {
        self.effectiveDate.formatted(.verbatim(
            "\(year: .defaultDigits)년 \(month: .defaultDigits)월 \(day: .defaultDigits)일",
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        ))
    }
}

// MARK: - DocumentArticleView

/// 문서의 조항 하나. `DocumentView` 안에 순서대로 넣는다.
///
/// ```swift
/// DocumentArticleView(title: "제1조 (목적)", content: "서비스의 이용 조건을 정해요.")
/// ```
public struct DocumentArticleView: View {

    /// 조항의 제목.
    private let title: String

    /// 조항의 본문.
    private let content: String

    /// 제목과 본문을 받는다.
    public init(title: String, content: String) {
        self.title = title
        self.content = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .s4) {
            Text(self.title).typography(.body3, weight: .semibold)
            Text(self.content).typography(.caption1, weight: .regular).foregroundStyle(.textIconSecondary)
        }
    }
}

#Preview {
    DocumentView(heading: "이용약관", effectiveDate: .now) {
        DocumentArticleView(title: "제1조 (목적)", content: "서비스의 이용 조건을 정해요.")
        DocumentArticleView(title: "제2조 (가입)", content: "만 14세 이상이면 가입할 수 있어요.")
    }
}
