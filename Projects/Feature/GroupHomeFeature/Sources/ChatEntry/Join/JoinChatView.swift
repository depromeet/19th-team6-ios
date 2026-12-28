import SwiftUI

import DesignSystem

// MARK: - JoinChatView

/// 초대코드를 입력하고 가입 결과를 확인하는 화면이다.
struct JoinChatView: View {

    /// 코드 입력과 입장 요청을 담당한다.
    let viewModel: JoinChatViewModel

    /// 현재 입력할 칸을 강조할 때 쓴다.
    @FocusState private var focused: Bool

    /// 코드 관련 오류를 입력란 아래에서 안내한다.
    var body: some View {
        VStack(alignment: .leading, spacing: .s8) {
            Text("초대코드")
                .typography(.caption1)
                .foregroundStyle(Color.textIconSecondary)
            self.input
            if let codeError = self.viewModel.codeError {
                Text(codeError.rawValue)
                    .typography(.caption2)
                    .foregroundStyle(Color.textIconDanger)
            }
            Spacer()
            Button("들어가기") {
                Task { await self.viewModel.join() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(!self.viewModel.canJoin)
            .padding(.bottom, .s16)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s32)
        .onAppear { self.focused = true }
    }

    /// 붙여넣기와 지우기는 한 입력창에서 처리하고 각 글자만 나눠 그린다.
    private var input: some View {
        let characters = Array(viewModel.code)
        return HStack(spacing: .s8) {
            ForEach(0 ..< ChatEntryPolicy.codeLength, id: \.self) { index in
                if index == ChatEntryPolicy.codeLength / 2 {
                    Text("-").typography(.body1).foregroundStyle(Color.textIconTertiary).padding(.horizontal, .s4)
                }
                self.cell(at: index, characters: characters)
            }
        }
        .accessibilityHidden(true)
        .overlay {
            TextField(
                "초대코드",
                text: Binding(get: { self.viewModel.code }, set: { self.viewModel.update(code: $0) }),
                prompt: Text("")
            )
            .keyboardType(.asciiCapable)
            .submitLabel(.go)
            .onSubmit { Task { await self.viewModel.join() } }
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .foregroundStyle(Color.clear)
            .tint(.clear)
            .focused(self.$focused)
            .frame(height: Layout.cellHeight)
            .contentShape(Rectangle())
            .onTapGesture { self.focused = true }
        }
    }

    /// 다음 입력 위치와 오류 상태를 테두리 색으로 구분한다.
    private func cell(at index: Int, characters: [Character]) -> some View {
        let active = self.focused && characters.count == index
        let border = active ? Color.brand500 : Color.clear
        return Text(characters.indices.contains(index) ? String(characters[index]) : "")
            .typography(.body1, weight: .semibold)
            .foregroundStyle(self.viewModel.invalidCode ? Color.textIconDanger : Color.textIconPrimaryBk)
            .frame(maxWidth: .infinity)
            .frame(height: Layout.cellHeight)
            .background(Color.bgWt, in: RoundedRectangle(cornerRadius: .r8))
            .overlay {
                if active {
                    Rectangle().fill(Color.brand500)
                        .frame(width: Space.s2.rawValue, height: Space.s20.rawValue)
                }
                RoundedRectangle(cornerRadius: .r8)
                    .strokeBorder(self.viewModel.invalidCode ? Color.textIconDanger : border)
            }
    }
}

// MARK: - Layout

/// 초대코드 한 칸의 높이다.
private enum Layout {

    static let cellHeight: CGFloat = 48
}
