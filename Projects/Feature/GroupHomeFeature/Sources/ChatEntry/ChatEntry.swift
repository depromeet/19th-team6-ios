import SwiftUI

import DesignSystem
import GroupDomain

public extension View {

    /// 그룹 홈에서 시트를 열고 생성 또는 입장 화면으로 이동한다.
    /// ```swift
    /// content.chatEntry(isPresented: $showingChatEntry, createGroupUseCase: create, joinGroupUseCase: join) { group in
    ///     selectedGroup = group
    /// }
    /// ```
    func chatEntry(
        isPresented: Binding<Bool>,
        createGroupUseCase: any CreateGroupUseCase,
        joinGroupUseCase: any JoinGroupUseCase,
        onSuccess: @escaping (GroupSummary) -> Void
    ) -> some View {
        modifier(ChatEntryModifier(
            isPresented: isPresented,
            createGroupUseCase: createGroupUseCase,
            joinGroupUseCase: joinGroupUseCase,
            onSuccess: onSuccess
        ))
    }
}

// MARK: - ChatDestination

/// 한 번의 입력 화면에만 해당하는 상태를 보관한다.
private enum ChatDestination: Identifiable {

    case create(CreateChatViewModel)
    case join(JoinChatViewModel)

    /// 같은 화면을 다시 열어도 이전 입력을 재사용하지 않는다.
    var id: ObjectIdentifier {
        switch self {
        case let .create(model): ObjectIdentifier(model)
        case let .join(model): ObjectIdentifier(model)
        }
    }
}

// MARK: - ChatEntryModifier

/// 그룹 홈 위에 메뉴를 올리고 선택한 화면으로 이동한다.
private struct ChatEntryModifier: ViewModifier {

    /// 그룹 홈이 제어하는 선택 시트 표시 여부다.
    @Binding var isPresented: Bool

    /// 생성 화면을 열 때 주입한다.
    let createGroupUseCase: any CreateGroupUseCase

    /// 입장 화면을 열 때 주입한다.
    let joinGroupUseCase: any JoinGroupUseCase

    /// 생성하거나 가입한 그룹을 호출자에게 전달한다.
    let onSuccess: (GroupSummary) -> Void

    /// 현재 표시 중인 전체 화면이다.
    @State private var destination: ChatDestination?

    /// 요청 성공 시 입력 화면을 닫는다.
    func body(content: Content) -> some View {
        content
            .accessibilityHidden(self.isPresented)
            .overlay {
                if self.isPresented {
                    Color.black.opacity(Layout.dimOpacity)
                        .ignoresSafeArea()
                        .onTapGesture { self.isPresented = false }
                        .transition(.opacity)
                }
            }
            .overlay(alignment: .bottom) {
                if self.isPresented {
                    self.sheet
                        .transition(.move(edge: .bottom))
                }
            }
            .dsAnimation(.slide, value: self.isPresented)
            .fullScreenCover(item: self.$destination) { route in
                switch route {
                case let .create(model):
                    self.form(title: "채팅방 만들기", request: model.request, dismissFailure: model.retryAfterFailure) {
                        CreateChatView(viewModel: model)
                    }
                case let .join(model):
                    self.form(title: "초대코드로 들어가기", request: model.request, dismissFailure: model.retryAfterFailure) {
                        JoinChatView(viewModel: model)
                    }
                }
            }
    }

    /// 그룹을 만들거나 초대코드로 들어가는 메뉴다.
    private var sheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.bgDisabled)
                .frame(width: Layout.handleWidth, height: Layout.handleHeight)
                .padding(.bottom, .s16)
            self.option(title: "새 채팅방 만들기", icon: {
                Image("chat_entry_add", bundle: .module)
                    .resizable().scaledToFit()
                    .frame(width: Space.s24.rawValue, height: Space.s24.rawValue)
                    .accessibilityHidden(true)
            }) {
                .create(CreateChatViewModel(createGroupUseCase: self.createGroupUseCase))
            }
            self.option(title: "초대코드로 들어가기", icon: { IconView(.peopleFill, size: .s24) }) {
                .join(JoinChatViewModel(joinGroupUseCase: self.joinGroupUseCase))
            }
            Button { self.isPresented = false } label: {
                Text("닫기")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(Color.textIconPrimaryBk)
                    .frame(maxWidth: .infinity)
                    .frame(height: Layout.rowHeight)
                    .overlay(Capsule().strokeBorder(Color.borderDefault))
                    .contentShape(Capsule())
            }
            .padding(.top, .s16)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s8)
        .padding(.bottom, .s6)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Radius.r24.rawValue, topTrailingRadius: Radius.r24.rawValue)
                .fill(Color.bgWt)
                .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityAction(.escape) { self.isPresented = false }
        .simultaneousGesture(DragGesture().onEnded { value in
            if value.translation.height > Layout.rowHeight { self.isPresented = false }
        })
    }

    /// 새 작업을 선택하면 이전 입력을 비우고 이동할 화면을 예약한다.
    private func option<Symbol: View>(
        title: String,
        @ViewBuilder icon: () -> Symbol,
        destination: @escaping () -> ChatDestination
    ) -> some View {
        Button {
            self.destination = destination()
            self.isPresented = false
        } label: {
            HStack(spacing: .s12) {
                icon()
                    .frame(width: Layout.iconSize, height: Layout.iconSize)
                    .background(Color.bgPrimary, in: Circle())
                Text(title).typography(.body3, weight: .semibold)
                Spacer()
            }
            .foregroundStyle(Color.textIconPrimaryBk)
            .frame(height: Layout.rowHeight)
            .contentShape(Rectangle())
        }
    }

    /// 두 입력 화면에 공통으로 쓰는 배경과 실패 안내다.
    private func form<Content: View>(
        title: String,
        request: ChatEntryRequest,
        dismissFailure: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            self.backButton(title: title)
            content()
        }
        .disabled(!request.canSubmit)
        .foregroundStyle(Color.textIconPrimaryBk)
        .background(Color.bgSecondary.ignoresSafeArea())
        .onChange(of: request.group?.id) {
            if let group = request.group {
                self.onSuccess(group)
                self.destination = nil
            }
        }
        .alert(request.failureMessage ?? "", isPresented: Binding(
            get: { request.hasFailed },
            set: { _ in dismissFailure() }
        )) {
            Button("확인", role: .cancel) {}
        }
    }

    /// 입력을 취소하고 그룹 홈으로 돌아간다.
    private func backButton(title: String) -> some View {
        Button { self.destination = nil } label: {
            HStack(spacing: .s8) {
                IconView(.chevronLeft, size: .s24)
                Text(title).typography(.body2, weight: .semibold)
            }
            .padding(.horizontal, .s16)
            .frame(height: Layout.headerHeight)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("뒤로 가기")
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgWt.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) {
            LinearGradient(colors: [.bgWt, .bgWt.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: Space.s16.rawValue)
                .offset(y: Space.s16.rawValue)
                .allowsHitTesting(false)
        }
    }
}

// MARK: - Layout

/// 선택 시트와 상단 바의 크기다.
private enum Layout {

    static let dimOpacity = 0.5
    static let handleWidth: CGFloat = 36
    static let handleHeight: CGFloat = 5
    static let iconSize: CGFloat = 40
    static let rowHeight: CGFloat = 56
    static let headerHeight: CGFloat = 48
}
