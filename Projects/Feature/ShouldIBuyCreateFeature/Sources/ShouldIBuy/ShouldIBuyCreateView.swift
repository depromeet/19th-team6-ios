import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDomain

// MARK: - ShouldIBuyCreateView

/// 살까말까와 뭐살까의 공통 작성 화면이다.
public struct ShouldIBuyCreateView: View {

    /// 이번 글에 한해 사용하는 작성 상태다.
    private let viewModel: ShouldIBuyViewModel
    /// 등록하거나 작성을 취소할 때 사용한다.
    @Environment(\.dismiss) private var dismiss
    /// 뒤로가기를 누르면 작성 내용을 버릴지 확인한다.
    @State private var showingDiscardDialog = false
    /// 마감시간을 편집할 때만 표시한다.
    @State private var showingDeadline = false
    /// 공개 범위 선택 시트를 표시한다.
    @State private var showingVisibility = false
    /// 사진이 준비될 때까지 등록을 막는다.
    @State private var loadingFirst = false
    /// 상품 B의 사진 변환은 A와 독립적으로 끝난다.
    @State private var loadingSecond = false
    /// 실패한 동작을 다시 시도할 수 있도록 안내한다.
    @State private var errorMessage: String?
    /// 시트를 열기 전에 키보드를 닫는다.
    @FocusState private var editing: Bool

    /// 앱에서 주입한 작성 상태를 받는다.
    public init(viewModel: ShouldIBuyViewModel) {
        self.viewModel = viewModel
    }

    /// 상단 제목과 등록 버튼을 고정하고 영수증만 스크롤한다.
    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: .s4) {
                IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                    self.editing = false
                    guard self.viewModel.draft.hasDraft else {
                        self.dismiss()
                        return
                    }

                    self.showingDiscardDialog = true
                }
                Text("\(self.voteTitle) 작성하기").typography(.body2, weight: .semibold)
                Spacer()
            }.frame(height: Layout.header).background(.bgWt)
            ScrollView {
                self.receipt.padding(.s16).focused(self.$editing)
            }.scrollDismissesKeyboard(.interactively)
            Button(self.viewModel.isPublishing ? "올리는 중…" : "투표 올리기") {
                Task { await self.publish() }
            }.buttonStyle(.ds(.primary)).disabled(!self.viewModel.canPublish || self.loadingFirst || self.loadingSecond)
                .padding(.horizontal, .s16).padding(.vertical, .s12)
        }
        .disabled(self.viewModel.isPublishing)
        .interactiveDismissDisabled(self.viewModel.isPublishing)
        .background(.bgPrimary).foregroundStyle(.textIconPrimaryBk).tint(.brand500)
        .allowsHitTesting(!self.showingDiscardDialog)
        .accessibilityHidden(self.showingDiscardDialog)
        .overlay {
            if self.showingDiscardDialog {
                DiscardVoteDialog(
                    title: self.voteTitle,
                    cancel: { self.showingDiscardDialog = false },
                    leave: { self.dismiss() }
                )
                .ignoresSafeArea()
            }
        }
        .task { await self.load() }
        .sheet(isPresented: self.$showingVisibility) {
            VisibilitySheet(
                groups: self.viewModel.groups,
                selection: self.viewModel.draft.visibility,
                confirm: self.viewModel.selectVisibility
            )
            .presentationBackground(Color.bgWt)
        }
        .sheet(isPresented: self.$showingDeadline) {
            VoteDeadlineSheet(
                selection: self.viewModel.draft.deadline ?? .oneDay,
                confirm: self.viewModel.selectDeadline
            )
            .presentationBackground(Color.bgWt)
        }
        .alert(
            self.errorMessage ?? "",
            isPresented: Binding(get: { self.errorMessage != nil }, set: { _ in self.errorMessage = nil })
        ) {
            Button("확인") {}
        }
    }

    /// 절취선은 영수증 카드가 구역 사이에 추가한다.
    private var receipt: some View {
        ReceiptCard {
            VoteContentSection(
                title: Binding(get: { self.viewModel.draft.title }, set: { self.viewModel.updateTitle($0) }),
                content: Binding(
                    get: { self.viewModel.draft.content },
                    set: { self.viewModel.updateContent($0) }
                )
            )
            switch self.viewModel.draft.products {
            case let .single(product):
                self.productSection(product, loading: self.$loadingFirst)
            case let .comparison(a, b):
                self.productSection(a, loading: self.$loadingFirst)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("상품 A")
                self.productSection(b, loading: self.$loadingSecond)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("상품 B")
            }
            VoteSettingsSection(visibility: self.viewModel.visibilityTitle, deadline: self.viewModel.draft.deadline) {
                self.editing = false
                Task { await self.load(open: true) }
            } onDeadline: {
                self.editing = false
                self.showingDeadline = true
            }
        }
    }

    /// 각 상품이 자신의 링크 시트와 사진 선택 상태를 갖는다.
    private func productSection(_ product: ProductDraft, loading: Binding<Bool>) -> some View {
        ProductInputView(product: product, loading: loading) {
            self.editing = false
            return self.viewModel.makeLinkEditor(product)
        }
    }

    /// 작성 화면과 이탈 안내에서 같은 이름을 쓴다.
    private var voteTitle: String {
        switch self.viewModel.draft.products {
        case .single: "살까말까"
        case .comparison: "뭐살까"
        }
    }

    /// 최초 조회에 실패하면 공개 범위를 누를 때 다시 불러온다.
    private func load(open: Bool = false) async {
        do {
            try await self.viewModel.loadIfNeeded()
            if open { self.showingVisibility = true }
        } catch {
            self.errorMessage = "그룹을 불러오지 못했어요. 공개범위를 다시 눌러주세요."
        }
    }

    /// 등록에 실패하면 작성한 내용을 유지한다.
    private func publish() async {
        do {
            if try await self.viewModel.publish() {
                self.dismiss()
            }
        } catch VoteCreationError.membershipChanged {
            self.errorMessage = "참여 중인 그룹이 변경됐어요. 공개범위를 다시 선택해주세요."
        } catch VoteCreationError.confirmationUnavailable {
            self.errorMessage = "등록 결과를 확인하지 못했어요. 다시 올리기 전에 그룹 채팅방을 확인해주세요."
        } catch {
            self.errorMessage = "투표를 올리지 못했어요. 다시 시도해주세요."
        }
    }
}

// MARK: - DiscardVoteDialog

/// 나가기를 확정한 경우에만 작성 화면을 닫는다.
private struct DiscardVoteDialog: View {

    /// 작성 중인 투표 이름이다.
    let title: String

    /// 작성 중인 내용을 보존하고 팝업만 닫는다.
    let cancel: () -> Void

    /// 등록하지 않고 작성 화면을 닫는다.
    let leave: () -> Void

    /// 경고 문구 아래에 취소와 나가기를 같은 너비로 배치한다.
    var body: some View {
        ZStack {
            Color.black.opacity(Constant.dimOpacity)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: .s16) {
                VStack(alignment: .leading, spacing: .s4) {
                    Text("\(self.title)를 나갈까요?")
                        .typography(.body1, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .accessibilityAddTraits(.isHeader)
                    Text("지금까지 쓴 내용이 모두 지워져요")
                        .typography(.body3)
                        .foregroundStyle(.textIconSecondary)
                }
                HStack(spacing: .s8) {
                    Button(role: .cancel, action: self.cancel) {
                        Text("취소")
                            .typography(.body3, weight: .semibold)
                            .foregroundStyle(.textIconPrimaryBk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, .s16)
                            .overlay(Capsule().strokeBorder(Color.borderDefault))
                            .contentShape(Capsule())
                    }
                    Button(role: .destructive, action: self.leave) {
                        Text("나가기")
                            .typography(.body3, weight: .semibold)
                            .foregroundStyle(.textIconPrimaryWt)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, .s16)
                            .background(Constant.danger, in: Capsule())
                            .contentShape(Capsule())
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, .s20)
            .padding(.top, .s24)
            .padding(.bottom, .s20)
            .background(.bgWt, in: RoundedRectangle(cornerRadius: .r24))
            .padding(.horizontal, .s32)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, self.cancel)
        }
    }
}

// MARK: - Constant

/// Figma 작성 중단 팝업의 배경과 위험 동작 색상이다.
private enum Constant {

    static let dimOpacity = 0.5
    static let danger = Color(red: 197 / 255, green: 49 / 255, blue: 61 / 255)
}

// MARK: - Layout

/// 안전 영역 아래 헤더 크기다.
private enum Layout {

    static let header: CGFloat = 54
}

#if DEBUG

    // MARK: - Preview

    /// 작성 화면의 입력 상태만 확인하고 네트워크와 저장소는 호출하지 않는다.
    private struct PreviewDependencies: FetchMyGroupsUseCase, FetchProductPreviewUseCase, CreateShouldIBuyUseCase {

        func execute() async throws -> [GroupSummary] {
            [GroupSummary(id: 1, name: "우리의 절약방", thumbnailURL: nil)]
        }

        func execute(url: URL) async throws -> ProductPreview {
            ProductPreview(url: url)
        }

        func execute(_ submission: VoteSubmission) async throws {}

        /// 상품명은 선택 입력이므로 가격만 입력한 경우도 확인한다.
        @MainActor
        func comparison(filled: Bool = false, names: Bool = false) -> ShouldIBuyCreateView {
            let model = ShouldIBuyViewModel(
                fetchMyGroupsUseCase: self,
                createShouldIBuyUseCase: self,
                fetchPreviewUseCase: self
            )
            model.startComparison()
            if filled, case let .comparison(a, b) = model.draft.products {
                model.updateTitle("어떤 헤드폰을 살까요?")
                model.updateContent("지금 쓰는 게 아직 멀쩡해 고민이에요.")
                model.selectDeadline(.oneDay)
                model.selectVisibility(VoteAudience(ids: [1]))
                a.updatePrice("159000")
                b.updatePrice("189000")
                if names {
                    a.name = "스튜디오 무선 헤드폰 블랙"
                    b.name = "에어 무선 헤드폰 화이트"
                }
            }
            return ShouldIBuyCreateView(viewModel: model)
        }
    }

    #Preview("뭐살까 기본") {
        PreviewDependencies().comparison()
    }

    #Preview("뭐살까 가격 입력") {
        PreviewDependencies().comparison(filled: true)
    }

    #Preview("뭐살까 상품명 입력") {
        PreviewDependencies().comparison(filled: true, names: true)
    }
#endif
