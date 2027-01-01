import PhotosUI
import SwiftUI

import DesignSystem

// MARK: - CreateChatView

/// 사진과 이름을 입력받는 그룹 생성 화면이다.
struct CreateChatView: View {

    /// 입력 정책과 생성 요청을 담당한다.
    let viewModel: CreateChatViewModel

    @State private var editingName = ""

    /// 시스템 사진 선택기의 표시 여부다.
    @State private var showingPicker = false

    /// 새로 선택한 항목이다. 기본 이미지일 때는 nil이다.
    @State private var selection: PhotosPickerItem?

    /// 이름 입력란의 테두리 색을 결정한다.
    @FocusState private var focused: Bool

    /// 키보드 위에 만들기 버튼을 고정한다.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: .s8) {
                self.avatar.frame(maxWidth: .infinity).padding(.bottom, .s24)
                Text("채팅방 이름")
                    .typography(.caption1)
                    .foregroundStyle(Color.textIconSecondary)
                self.nameField
            }
            .padding(.top, .s32)
            .padding(.top, .s4)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button("만들기") {
                Task { await self.viewModel.create() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.viewModel.canCreate)
            .padding(.top, .s24)
            .padding(.bottom, .s6)
            .background {
                LinearGradient(colors: [.bgPrimary.opacity(0), .bgPrimary], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea(edges: .bottom)
                    .padding(.horizontal, -Space.s16.rawValue)
            }
        }
        .padding(.horizontal, .s16)
    }

    /// 입력한 이름과 남은 분량을 확인할 수 있다.
    private var nameField: some View {
        HStack {
            TextField(
                "예) 우리의 절약방",
                text: self.$editingName,
                prompt: Text("예) 우리의 절약방").foregroundColor(.textIconTertiary)
            )
            .typography(.body3)
            .tint(Color.brand500)
            .onChange(of: self.viewModel.name, initial: true) { _, name in
                self.editingName = name
            }
            .onChange(of: self.editingName) { _, value in
                self.viewModel.edit(name: value)
                if self.viewModel.name != value { self.editingName = self.viewModel.name }
            }
            .focused(self.$focused)
            Text("\(self.viewModel.name.count)/\(ChatEntryPolicy.nameLimit)")
                .typography(.caption2)
                .foregroundStyle(Color.textIconTertiary)
        }
        .padding(.horizontal, .s16)
        .frame(height: Layout.fieldHeight)
        .background(Color.bgWt, in: RoundedRectangle(cornerRadius: .r8))
        .overlay {
            RoundedRectangle(cornerRadius: .r8)
                .strokeBorder(self.focused ? Color.brand500 : Color.borderDefault)
        }
    }

    /// 선택한 사진이 없으면 디자인 시스템의 캐릭터를 보여 준다.
    @ViewBuilder private var thumbnail: some View {
        if let photo = viewModel.photo, let image = UIImage(data: photo) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Image("group_character", bundle: .module).resizable().scaledToFit().frame(width: Layout.characterWidth)
        }
    }

    /// 사진을 교체하거나 기본 캐릭터로 되돌릴 수 있다.
    private var avatar: some View {
        Button { self.showingPicker = true } label: {
            self.thumbnail
                .frame(width: Layout.diameter, height: Layout.diameter)
                .background(Color.brand50)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.borderSubtleLight))
                .overlay(alignment: .bottomTrailing) { self.camera }
        }
        .accessibilityLabel("채팅방 사진 선택")
        .contextMenu {
            if self.viewModel.photo != nil {
                Button("기본 이미지 적용") {
                    self.selection = nil
                    self.viewModel.restoreDefaultPhoto()
                }
            }
        }
        .photosPicker(isPresented: self.$showingPicker, selection: self.$selection, matching: .images)
        .task(id: self.selection) { await self.loadPhoto() }
        .alert(
            "사진을 불러올 수 없어요",
            isPresented: Binding(
                get: { self.viewModel.photoFailed },
                set: { _ in self.viewModel.dismissPhotoFailure() }
            )
        ) {
            Button("확인", role: .cancel) {}
        }
    }

    /// 사진 우측 하단에 겹치는 편집 아이콘이다.
    private var camera: some View {
        IconView(.cameraFill, size: .s16)
            .foregroundStyle(Color.textIconSecondary)
            .frame(width: Layout.badge, height: Layout.badge)
            .background(Color.bgWt, in: Circle())
            .overlay(Circle().strokeBorder(Color.borderDefault))
            .offset(x: Space.s4.rawValue, y: Space.s4.rawValue)
    }

    /// 시스템 선택 항목은 화면에서만 다루고 원본 데이터 읽기를 전달한다.
    private func loadPhoto() async {
        guard let selection else {
            return
        }

        await self.viewModel.loadPhoto {
            try await selection.loadTransferable(type: Data.self)
        }
        if self.viewModel.photoFailed, self.selection == selection {
            self.selection = nil
        }
    }
}

// MARK: - Layout

/// 그룹 사진과 입력란의 크기다.
private enum Layout {

    static let fieldHeight: CGFloat = 56
    static let diameter: CGFloat = 80
    static let characterWidth: CGFloat = 52
    static let badge: CGFloat = 28
}
