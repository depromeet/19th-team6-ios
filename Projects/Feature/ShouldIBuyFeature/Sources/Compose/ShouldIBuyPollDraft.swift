/// 구매 고민 투표의 작성 중인 입력을 보관합니다.
struct ShouldIBuyPollDraft {

    /// 작성 중인 투표 형식입니다.
    private(set) var pollFormat: ShouldIBuyPollFormat = .singleProduct

    /// 입력 중인 투표 제목입니다.
    var pollTitle = ""

    /// 입력 중인 구매 고민 내용입니다.
    var pollDescription = ""

    /// 살까말까 투표의 상품 입력입니다.
    var singleProductInput = ShouldIBuyProductInput()

    /// 뭐 사지 투표의 상품 A 입력입니다.
    var productAInput = ShouldIBuyProductInput()

    /// 뭐 사지 투표의 상품 B 입력입니다.
    var productBInput = ShouldIBuyProductInput()

    /// 공개할 그룹 식별자입니다.
    var selectedGroupIDs: Set<String> = []

    /// 커뮤니티에 공개할지 나타냅니다.
    var sharesToCommunity = false

    /// 화면에서 고른 마감 선택지입니다.
    var selectedDeadlineOption: ShouldIBuyDeadlineOption?

    /// 투표 형식을 바꿀 때 지워지는 입력이 있는지 확인합니다.
    var hasDiscardablePollInput: Bool {
        !self.pollTitle.isEmpty || !self.pollDescription.isEmpty
            || self.singleProductInput.hasProductInput || self.productAInput.hasProductInput
            || self.productBInput.hasProductInput || !self.selectedGroupIDs.isEmpty || self.sharesToCommunity
    }

    /// 마감 선택을 보존하고 새 투표 형식으로 입력을 초기화합니다.
    mutating func reset(for pollFormat: ShouldIBuyPollFormat) {
        let selectedDeadlineOption = self.selectedDeadlineOption
        self = Self()
        self.pollFormat = pollFormat
        self.selectedDeadlineOption = selectedDeadlineOption
    }
}
