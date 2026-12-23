import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCreateView

/// 단일 상품의 구매 여부를 묻는 투표를 작성한다.
public struct ShouldIBuyCreateView: View {

    /// 이번 글에 한해 사용하는 작성 상태다.
    private let viewModel: VoteCreateViewModel
    /// 등록 성공 후 그룹 홈에 글을 전달한다.
    private let onPublish: (ShouldIBuyPost) -> Void
    /// 등록하거나 작성을 취소할 때 사용한다.
    @Environment(\.dismiss) private var dismiss
    /// 뒤로가기를 누르면 작성 내용을 버릴지 확인한다.
    @State private var showingDiscardDialog = false
    /// 마감시간을 편집할 때만 표시한다.
    @State private var showingDeadline = false
    /// 공개 범위 선택 시트를 표시한다.
    @State private var showingVisibility = false
    /// 링크 편집을 시작할 때만 임시 상태를 만든다.
    @State private var linkEditor: ProductLinkViewModel?
    /// 사진이 준비될 때까지 등록을 막는다.
    @State private var loadingPhotos = false
    /// 실패한 동작을 다시 시도할 수 있도록 안내한다.
    @State private var errorMessage: String?
    /// 시트를 열기 전에 키보드를 닫는다.
    @FocusState private var editing: Bool

    /// 앱에서 주입한 작성 상태와 등록 후 동작을 받는다.
    public init(viewModel: VoteCreateViewModel, onPublish: @escaping (ShouldIBuyPost) -> Void) {
        self.viewModel = viewModel
        self.onPublish = onPublish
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
                Text("살까말까 작성하기").typography(.body2, weight: .semibold)
                Spacer()
            }.frame(height: Layout.header).background(.bgWt)
            ScrollView {
                self.receipt.padding(.s16).focused(self.$editing)
            }.scrollDismissesKeyboard(.interactively)
            Button("투표 올리기") {
                Task { await self.publish() }
            }.buttonStyle(.ds(.primary)).disabled(!self.viewModel.canPublish || self.loadingPhotos)
                .padding(.horizontal, .s16).padding(.vertical, .s12)
        }
        .disabled(self.viewModel.isPublishing)
        .background(.bgPrimary).foregroundStyle(.textIconPrimaryBk).tint(.brand500)
        .allowsHitTesting(!self.showingDiscardDialog)
        .accessibilityHidden(self.showingDiscardDialog)
        .overlay {
            if self.showingDiscardDialog {
                DiscardVoteDialog(
                    cancel: { self.showingDiscardDialog = false },
                    leave: { self.dismiss() }
                )
                .ignoresSafeArea()
            }
        }
        .task { await self.load() }
        .sheet(item: self.$linkEditor) { editor in
            ProductLinkSheet(viewModel: editor, confirm: self.viewModel.updateLink)
                .presentationBackground(Color.bgWt)
        }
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
            ProductInputView(product: self.viewModel.draft.product, onPrice: self.viewModel.updatePrice,
                             name: Binding(
                                 get: { self.viewModel.draft.product.name },
                                 set: { self.viewModel.updateProductName($0) }
                             ),
                             onLink: {
                                 self.linkEditor = self.viewModel.makeLinkEditor()
                             },
                             picker: PhotoPickerView(
                                 photos: self.viewModel.draft.product.photos,
                                 onAdd: self.viewModel.addPhotos,
                                 onRemove: self.viewModel.removePhoto,
                                 isLoading: self.$loadingPhotos
                             ))
            VoteSettingsSection(visibility: self.viewModel.visibilityTitle, deadline: self.viewModel.draft.deadline) {
                self.editing = false
                Task { await self.load(open: true) }
            } onDeadline: {
                self.editing = false
                self.showingDeadline = true
            }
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
            if let post = try await self.viewModel.publish() {
                self.onPublish(post)
                self.dismiss()
            }
        } catch {
            self.errorMessage = "투표를 올리지 못했어요. 다시 시도해주세요."
        }
    }
}

// MARK: - DiscardVoteDialog

/// 나가기를 확정한 경우에만 작성 화면을 닫는다.
private struct DiscardVoteDialog: View {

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
                    Text("살까말까를 나갈까요?")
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
