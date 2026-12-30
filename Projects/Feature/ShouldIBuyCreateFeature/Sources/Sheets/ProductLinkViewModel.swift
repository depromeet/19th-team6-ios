import Foundation
import Observation

import ShouldIBuyDomain

/// 시트가 열려 있는 동안 주소와 미리보기만 편집한다.
@MainActor
@Observable
final class ProductLinkViewModel: Identifiable {

    /// 확정하기 전의 주소다.
    private(set) var value: String
    /// 입력값이 바뀌면 이전 결과를 즉시 비운다.
    private(set) var current: ProductPreview?
    /// 처음에 저장된 링크가 있어야 삭제할 수 있다.
    private let canRemove: Bool
    /// 동일한 주소를 다시 입력해도 이전 응답을 구분한다.
    private(set) var revision = 0
    /// Return을 눌렀을 때는 입력 대기 시간을 생략한다.
    private var immediate = false
    /// 미리보기 조회 구현을 외부에서 받는다.
    @ObservationIgnored private let fetchPreviewUseCase: any FetchProductPreviewUseCase

    /// 기존 주소를 복사해 편집을 시작한다.
    init(value: String, fetchPreviewUseCase: any FetchProductPreviewUseCase) {
        self.value = value
        self.canRemove = !value.isEmpty
        self.fetchPreviewUseCase = fetchPreviewUseCase
    }

    /// 기존 주소를 지우고 확정하면 첨부를 해제한다.
    var removing: Bool {
        self.canRemove && self.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// nil은 미완성 입력이고 빈 문자열은 삭제다.
    var result: String? { self.removing ? "" : self.current?.url.absoluteString }

    /// 타이핑 중에는 이전 링크를 등록할 수 없다.
    func update(_ text: String) {
        self.revision += 1
        self.immediate = false
        self.value = text
        self.current = nil
    }

    /// Return을 누르면 아직 완료되지 않은 조회를 바로 시작한다.
    func submitAddress() {
        guard self.current == nil, !self.immediate else {
            return
        }
        self.immediate = true
        self.revision += 1
    }

    /// 입력이 멈춘 뒤 조회하고 가장 최근 요청의 응답만 표시한다.
    func loadPreview() async {
        guard let url = ProductDraft.parseLink(self.value) else {
            return
        }
        let revision = self.revision
        if !self.immediate { try? await Task.sleep(for: .milliseconds(550)) }
        guard !Task.isCancelled, revision == self.revision else {
            return
        }
        let preview: ProductPreview
        do {
            preview = try await self.fetchPreviewUseCase.execute(url: url)
        } catch is CancellationError {
            return
        } catch {
            // 미리보기를 제공하지 않는 사이트도 링크만 첨부할 수 있다.
            preview = ProductPreview(url: url)
        }
        guard !Task.isCancelled, revision == self.revision else {
            return
        }
        self.current = preview
    }
}
