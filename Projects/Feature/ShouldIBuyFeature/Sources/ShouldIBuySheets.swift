import Foundation
import SwiftUI

import ShouldIBuyDomain

// MARK: - ShouldIBuyLinkSheet

/// 상품 링크를 추가하거나 수정하는 시트입니다.
@MainActor
struct ShouldIBuyLinkSheet {

    /// 선택을 완료하면 갱신할 링크입니다.
    @Binding private var url: URL?

    /// 입력 중인 링크입니다.
    @State private var input: String

    /// 링크 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 기존 링크로 편집을 시작합니다.
    init(url: Binding<URL?>) {
        self._url = url
        self._input = State(initialValue: url.wrappedValue?.absoluteString ?? "")
    }
}

// MARK: - View

extension ShouldIBuyLinkSheet: View {

    /// 상품 링크의 입력 영역입니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "링크 추가", actionTitle: "추가하기", isActionDisabled: self.validURL == nil) {
            self.url = self.validURL
            self.dismiss()
        } content: {
            TextField("상품 링크를 붙여넣어주세요", text: self.$input, axis: .vertical)
                .keyboardType(.URL)
                .textContentType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(12)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            if self.url != nil {
                Button("링크 삭제", role: .destructive) {
                    self.url = nil
                    self.dismiss()
                }
            }
        }
        .presentationDetents([.height(290), .large])
    }

    /// 실제로 열 수 있는 HTTP 및 HTTPS 링크만 받습니다.
    private var validURL: URL? {
        let input = self.input.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = input.contains("://") ? input : "https://\(input)"
        guard !input.isEmpty,
              !input.contains(where: \.isWhitespace),
              let url = URL(string: normalized),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = url.host(), !host.isEmpty, url.user() == nil
        else { return nil }
        return url
    }
}

// MARK: - ShouldIBuyAudienceSheet

/// 그룹과 커뮤니티 공개 여부를 선택하는 시트입니다.
@MainActor
struct ShouldIBuyAudienceSheet {

    /// 선택할 수 있는 그룹입니다.
    let groups: [ShouldIBuy.Group]

    /// 그룹 식별자별 커버 리소스 이름입니다.
    private let groupImageNames: [String: String]

    /// 선택 완료 시 갱신할 그룹입니다.
    @Binding private var groupIDs: Set<String>

    /// 선택 완료 시 갱신할 커뮤니티 여부입니다.
    @Binding private var isCommunitySelected: Bool

    /// 선택 중인 그룹입니다.
    @State private var selectedIDs: Set<String>

    /// 선택 중인 커뮤니티 여부입니다.
    @State private var includesCommunity: Bool

    /// 공개범위 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 저장된 공개범위에서 편집을 시작합니다.
    init(
        groups: [ShouldIBuy.Group],
        groupImageNames: [String: String],
        groupIDs: Binding<Set<String>>,
        isCommunitySelected: Binding<Bool>
    ) {
        self.groups = groups
        self.groupImageNames = groupImageNames
        self._groupIDs = groupIDs
        self._isCommunitySelected = isCommunitySelected
        self._selectedIDs = State(initialValue: groupIDs.wrappedValue)
        self._includesCommunity = State(initialValue: isCommunitySelected.wrappedValue)
    }
}

// MARK: - View

extension ShouldIBuyAudienceSheet: View {

    /// 그룹 다중 선택과 커뮤니티 선택을 표시합니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "공개범위 선택", actionTitle: "선택 완료") {
            self.groupIDs = self.selectedIDs
            self.isCommunitySelected = self.includesCommunity
            self.dismiss()
        } content: {
            Text("여러 그룹을 고르면 그룹마다 따로 올라가요")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(self.groups) { group in
                self.groupRow(group)
            }
            Divider()
            Toggle(isOn: self.$includesCommunity) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("커뮤니티에도 올리기").font(.subheadline.weight(.semibold))
                    Text("익명의 사람들도 보고 투표할 수 있어요")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    /// 그룹 하나의 정보와 선택 상태를 표시합니다.
    private func groupRow(_ group: ShouldIBuy.Group) -> some View {
        let isSelected = self.selectedIDs.contains(group.id)
        return Button {
            if isSelected {
                self.selectedIDs.remove(group.id)
            } else {
                self.selectedIDs.insert(group.id)
            }
        } label: {
            HStack {
                if let coverName = self.groupImageNames[group.id] {
                    Image(coverName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(group.name).font(.subheadline.weight(.semibold))
                    Text(group.members).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - ShouldIBuyDeadlineSheet

/// 투표의 마감 기간을 선택하는 시트입니다.
@MainActor
struct ShouldIBuyDeadlineSheet {

    /// 선택 완료 시 갱신할 투표 기간입니다.
    @Binding private var duration: ShouldIBuy.Duration?

    /// 시트에서 고르고 있는 기간입니다.
    @State private var selectedDuration: ShouldIBuy.Duration

    /// 기간을 표시할 문구를 제공합니다.
    private let label: (ShouldIBuy.Duration) -> String

    /// 마감 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 이전 기간 또는 기본 24시간을 표시합니다.
    init(duration: Binding<ShouldIBuy.Duration?>, label: @escaping (ShouldIBuy.Duration) -> String) {
        self._duration = duration
        self._selectedDuration = State(initialValue: duration.wrappedValue ?? .day)
        self.label = label
    }
}

// MARK: - View

extension ShouldIBuyDeadlineSheet: View {

    /// 마감 기간을 스크롤해서 선택합니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "투표 마감시간 설정", actionTitle: "설정하기") {
            self.duration = self.selectedDuration
            self.dismiss()
        } content: {
            Picker("투표 마감 기간", selection: self.$selectedDuration) {
                ForEach(ShouldIBuy.Duration.allCases, id: \.self) { duration in
                    Text(self.label(duration)).tag(duration)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - ShouldIBuySheetFrame

/// 작성 시트의 공통 제목, 닫기, 확인 버튼을 제공합니다.
@MainActor
private struct ShouldIBuySheetFrame<Content: View> {

    /// 시트 제목입니다.
    let title: String

    /// 하단 확인 버튼 제목입니다.
    let actionTitle: String

    /// 하단 확인 버튼의 비활성화 여부입니다.
    let isActionDisabled: Bool

    /// 하단 확인 버튼을 눌렀을 때 실행합니다.
    let action: () -> Void

    /// 시트에 표시할 입력 내용입니다.
    let content: Content

    /// 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 공통 레이아웃에 입력 내용과 동작을 연결합니다.
    init(
        title: String,
        actionTitle: String,
        isActionDisabled: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.isActionDisabled = isActionDisabled
        self.action = action
        self.content = content()
    }
}

// MARK: - View

extension ShouldIBuySheetFrame: View {

    /// 세로로 스크롤할 수 있는 시트입니다.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(self.title)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button {
                    self.dismiss()
                } label: {
                    Image("ShouldIBuyClose")
                }
                .accessibilityLabel("닫기")
                .buttonStyle(.plain)
                .padding(8)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    self.content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: self.action) {
                Text(self.actionTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .disabled(self.isActionDisabled)
        }
        .padding(16)
    }
}
