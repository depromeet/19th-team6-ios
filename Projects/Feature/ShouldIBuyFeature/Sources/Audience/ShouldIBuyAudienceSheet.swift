import SwiftUI

// MARK: - ShouldIBuyAudienceSheet

/// 그룹과 커뮤니티 공개 여부를 선택하는 시트입니다.
@MainActor
struct ShouldIBuyAudienceSheet {

    /// 선택할 수 있는 그룹입니다.
    let groups: [ShouldIBuyAudienceGroup]

    /// 그룹 식별자별 커버 리소스 이름입니다.
    private let groupImageNames: [String: String]

    /// 선택 완료 시 갱신할 그룹입니다.
    @Binding private var selectedGroupIDs: Set<String>

    /// 선택 완료 시 갱신할 커뮤니티 여부입니다.
    @Binding private var sharesToCommunity: Bool

    /// 선택 중인 그룹입니다.
    @State private var pendingGroupIDs: Set<String>

    /// 선택 중인 커뮤니티 여부입니다.
    @State private var pendingCommunitySharing: Bool

    /// 공개범위 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 저장된 공개범위에서 편집을 시작합니다.
    init(
        groups: [ShouldIBuyAudienceGroup],
        groupImageNames: [String: String],
        selectedGroupIDs: Binding<Set<String>>,
        sharesToCommunity: Binding<Bool>
    ) {
        self.groups = groups
        self.groupImageNames = groupImageNames
        self._selectedGroupIDs = selectedGroupIDs
        self._sharesToCommunity = sharesToCommunity
        self._pendingGroupIDs = State(initialValue: selectedGroupIDs.wrappedValue)
        self._pendingCommunitySharing = State(initialValue: sharesToCommunity.wrappedValue)
    }
}

// MARK: - View

extension ShouldIBuyAudienceSheet: View {

    /// 그룹 다중 선택과 커뮤니티 선택을 표시합니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "공개범위 선택", actionTitle: "선택 완료") {
            self.selectedGroupIDs = self.pendingGroupIDs
            self.sharesToCommunity = self.pendingCommunitySharing
            self.dismiss()
        } content: {
            Text("여러 그룹을 고르면 그룹마다 따로 올라가요")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(self.groups) { group in
                self.groupRow(group)
            }
            Divider()
            Toggle(isOn: self.$pendingCommunitySharing) {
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
    private func groupRow(_ group: ShouldIBuyAudienceGroup) -> some View {
        let isSelected = self.pendingGroupIDs.contains(group.id)
        return Button {
            if isSelected {
                self.pendingGroupIDs.remove(group.id)
            } else {
                self.pendingGroupIDs.insert(group.id)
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
