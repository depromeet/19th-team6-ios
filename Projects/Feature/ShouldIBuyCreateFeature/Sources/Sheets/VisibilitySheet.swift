import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDomain

// MARK: - VisibilitySheet

/// 투표 공개 범위를 고른다.
struct VisibilitySheet: View {

    /// 사용자가 가입한 그룹이다.
    let groups: [GroupSummary]
    /// 선택하기를 누르기 전에는 원본을 바꾸지 않는다.
    @State var selection: VoteAudience
    /// 공개 범위를 확정한다.
    let confirm: (VoteAudience) -> Void
    /// 선택을 확정하거나 편집을 취소하면 창을 닫는다.
    @Environment(\.dismiss) private var dismiss
    /// 현재 너비에서 줄바꿈까지 반영한 전체 칩 높이다.
    @State private var chipHeight: CGFloat?

    /// 스크롤 영역을 제외한 고정 요소의 실제 높이를 계산한다.
    @State private var panelHeight: CGFloat = 0
    /// 현재 화면에서 칩 목록에 할당된 높이다.
    @State private var viewportHeight: CGFloat = 0

    /// 첫 배치 이후에는 모든 칩이 들어가는 높이를 요청한다.
    private var sheetHeight: CGFloat {
        guard self.panelHeight > 0 else {
            return Layout.initialHeight
        }
        return self.panelHeight + max(0, (self.chipHeight ?? 0) - self.viewportHeight)
    }

    /// 칩이 늘면 위로 확장하고 화면을 넘을 때만 목록을 스크롤한다.
    var body: some View {
        VStack(spacing: .s24) {
            SheetHeader(title: "공개범위 선택") { self.dismiss() }
            VStack(spacing: .s24) {
                if self.groups.isEmpty {
                    self.emptyNotice
                } else {
                    ScrollView {
                        ChipLayout {
                            ForEach(self.groups) { group in self.chip(group) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { self.chipHeight = $0 }
                    }
                    .frame(idealHeight: self.chipHeight, maxHeight: self.chipHeight)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { self.viewportHeight = $0 }
                    .scrollBounceBehavior(.basedOnSize)
                    .layoutPriority(-1)
                }
                // TODO: 커뮤니티를 출시할 때 "커뮤니티에도 올리기" 토글을 다시 넣는다. MVP에서는 그룹에만 올린다.
            }
            .layoutPriority(-1)
            if self.groups.isEmpty {
                Button("확인") { self.dismiss() }
                    .buttonStyle(.ds(.primary))
            } else {
                Button("선택하기") {
                    self.confirm(self.selection)
                    self.dismiss()
                }.buttonStyle(.ds(.primary)).disabled(!self.selection.isValid)
            }
        }.padding(.horizontal, .s16).padding(.top, .s24).padding(.bottom, .s12)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { self.panelHeight = $0 }
            .presentationDetents([.height(self.sheetHeight)])
            .presentationDragIndicator(.hidden)
            .foregroundStyle(.textIconPrimaryBk)
    }

    /// 참여한 채팅방이 없어 고를 것이 없을 때 칩 자리에 보인다.
    private var emptyNotice: some View {
        Text("참여한 채팅방이 없어요")
            .typography(.body3)
            .foregroundStyle(.textIconSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 선택된 그룹은 초록색으로 표시한다.
    private func chip(_ group: GroupSummary) -> some View {
        let selected = self.selection.ids.contains(group.id)
        return Button {
            self.selection = self.selection.toggling(groupID: group.id)
        } label: {
            HStack(spacing: .s6) {
                AsyncImage(url: group.thumbnailURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    IconView(.peopleFill, size: .s18).foregroundStyle(.textIconTertiary)
                }.frame(width: Space.s24.rawValue, height: Space.s24.rawValue).background(.bgSecondary)
                    .clipShape(Circle())
                Text(group.name).typography(.caption1, weight: .medium).lineLimit(1)
            }.padding(.leading, .s4).padding(.trailing, .s12).padding(.vertical, .s4)
                .foregroundStyle(selected ? Color.brand700 : .textIconSecondary)
                .background(selected ? Color.brand50 : .bgWt, in: Capsule())
                .overlay(Capsule().strokeBorder(selected ? Color.brand500 : .borderDefault))
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - ChipLayout

/// 그룹 이름 길이에 맞춰 다음 줄로 넘긴다.
private struct ChipLayout: SwiftUI.Layout {

    /// 화면 너비에 맞춘 위치와 전체 높이를 구한다.
    private func positions(_ width: CGFloat, _ views: Subviews) -> ([CGPoint], CGFloat) {
        var points: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var bottom: CGFloat = 0
        for view in views {
            let size = view.sizeThatFits(.init(width: width, height: nil))
            if x > 0, x + size.width > width {
                x = 0
                y = bottom + Space.s8.rawValue
            }
            points.append(CGPoint(x: x, y: y))
            bottom = max(bottom, y + size.height)
            x += size.width + Space.s8.rawValue
        }
        return (points, bottom)
    }

    /// 줄바꿈을 포함한 크기다.
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: self.positions(width, subviews).1)
    }

    /// 왼쪽 위부터 차례로 놓는다.
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, point) in zip(subviews, self.positions(bounds.width, subviews).0) {
            let size = view.sizeThatFits(.init(width: bounds.width, height: nil))
            view.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .init(size))
        }
    }
}

// MARK: - Layout

/// 실제 높이를 측정하기 전 두 줄 기준의 시트 크기다.
private enum Layout {

    static let initialHeight: CGFloat = 324
}

#Preview("참여한 채팅방 없음") {
    Color.bgSecondary
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            VisibilitySheet(groups: [], selection: VoteAudience()) { _ in }
                .presentationBackground(Color.bgWt)
        }
}
