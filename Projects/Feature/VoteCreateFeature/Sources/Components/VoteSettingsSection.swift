import SwiftUI

import DesignSystem
import ShouldIBuyDomain

/// 확정된 공개 대상과 마감시간을 표시한다.
struct VoteSettingsSection: View {

    /// 선택한 그룹 이름을 요약한 문구다.
    let visibility: String
    /// 등록 후 투표를 받을 기간이다.
    let deadline: VoteDuration?
    /// 공개 대상을 선택한다.
    let onVisibility: () -> Void
    /// 투표 기간을 선택한다.
    let onDeadline: () -> Void

    /// 각각의 행 전체를 누를 수 있다.
    var body: some View {
        VStack(spacing: .s16) {
            self.row("공개범위", value: self.visibility, action: self.onVisibility) { IconView(.peopleFill, size: .s20) }
            self.row("마감시간", value: self.deadline?.title ?? "마감시간을 선택해주세요", action: self.onDeadline) {
                Image("Deadline", bundle: .module).resizable().frame(
                    width: Space.s20.rawValue,
                    height: Space.s20.rawValue
                )
            }
        }.padding(.horizontal, .s20).padding(.vertical, .s16)
    }

    /// 항목 이름과 선택한 값을 두 줄로 나눈다.
    private func row(_ label: String, value: String, action: @escaping () -> Void,
                     @ViewBuilder icon: () -> some View) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: .s4) {
                    HStack(spacing: .s8) { icon(); Text(label) }.foregroundStyle(.textIconTertiary)
                    Text(value).lineLimit(1)
                }.typography(.caption1, weight: .medium)
                Spacer()
                IconView(.chevronRight, size: .s24)
            }.contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}
