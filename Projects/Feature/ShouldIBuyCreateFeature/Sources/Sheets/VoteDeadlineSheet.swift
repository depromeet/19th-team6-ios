import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - VoteDeadlineSheet

/// 설정하기 전까지 휠의 선택은 임시로 유지한다.
struct VoteDeadlineSheet: View {

    /// 현재 휠에 맞춘 기간이다.
    @State var selection: VoteDuration
    /// 최종 선택을 반영한다.
    let confirm: (VoteDuration) -> Void
    /// 닫을 때 임시 선택을 버린다.
    @Environment(\.dismiss) private var dismiss

    /// 기본 선택은 화면에서 전달받은 기간이다.
    var body: some View {
        VStack(spacing: .s16) {
            SheetHeader(title: "투표 마감시간 설정") { self.dismiss() }
            Picker("투표 마감시간", selection: self.$selection) {
                ForEach(VoteDuration.allCases, id: \.self) { value in
                    Text(value.title).typography(.body3, weight: .semibold).tag(value)
                }
            }.pickerStyle(.wheel).labelsHidden().frame(maxHeight: .infinity)
            Button("설정하기") {
                self.confirm(self.selection)
                self.dismiss()
            }.buttonStyle(.ds(.primary))
        }.padding(.horizontal, .s16).padding(.top, .s24).padding(.bottom, .s12)
            .presentationDetents([.height(Layout.height)]).presentationDragIndicator(.hidden)
    }
}

// MARK: - SheetHeader

/// 작성 시트에서 닫기 동작을 공유한다.
struct SheetHeader: View {

    /// 설정하려는 항목 이름이다.
    let title: String
    /// 변경을 취소한다.
    let close: () -> Void

    /// 제목 오른쪽에서 시트를 닫는다.
    var body: some View {
        HStack {
            Text(self.title).typography(.body2, weight: .semibold)
            Spacer()
            // 시안의 여백은 눌리는 영역 32pt가 기준이라, 24pt인 자리를 그만큼 넓힌다.
            IconButton(.close, touchSize: .small, accessibilityLabel: "닫기") { self.close() }
                .padding(.s4)
        }.foregroundStyle(.textIconPrimaryBk)
    }
}

// MARK: - Layout

/// 하단 안전 영역을 제외한 높이다.
private enum Layout {

    static let height: CGFloat = 380
}
