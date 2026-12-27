import Combine
import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세의 글 영역 ViewModel.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 보여 줄 살까말까. 구독으로만 받고, 받기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// 살까말까 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummaryUseCase: any ObserveSummaryUseCase

    /// 살까말까 하나를 받아 오는 UseCase.
    private let loadSummaryUseCase: any LoadSummaryUseCase

    /// 식별자와 UseCase를 받아 만들고, 살까말까 구독을 시작한다.
    init(
        id: ShouldIBuy.ID,
        observeSummaryUseCase: any ObserveSummaryUseCase,
        loadSummaryUseCase: any LoadSummaryUseCase
    ) {
        self.id = id
        self.observeSummaryUseCase = observeSummaryUseCase
        self.loadSummaryUseCase = loadSummaryUseCase
        self.bind()
    }

    /// 살까말까 구독을 시작한다.
    private func bind() {
        self.observeSummaryUseCase.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.summary = summary
            }
            .store(in: &self.cancellables)
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 글을 받아 오게 한다. 받은 글은 구독으로 온다.
    func reload() async {
        // TODO: 화면 상태와 에러 처리 PR에서 조회 실패를 처리한다.
        try? await self.loadSummaryUseCase.execute(id: self.id)
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. A/B 투표는 "뭐살까", 단품이거나 글을 받기 전이면 "살까말까"다.
    var screenTitle: String {
        switch self.summary?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }
}
