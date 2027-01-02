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

// TODO: `DSSheetHeader`의 여백을 시안에 맞추면 이 타입을 지우고 바로 쓴다.
/// 작성 시트가 함께 쓰는 제목과 닫기 버튼. 모양은 `DSSheetHeader`를 따르고 여백만 더한다.
/// 시안의 여백은 닫기 버튼의 눌리는 영역 32pt가 기준인데, `DSSheetHeader`에서는 24pt만 차지한다.
struct SheetHeader: View {

    /// 설정하려는 항목 이름이다.
    let title: String
    /// 변경을 취소한다.
    let close: () -> Void

    /// 모자란 4pt씩을 위아래와 오른쪽에 더한다.
    var body: some View {
        DSSheetHeader(title: self.title, onClose: self.close)
            .padding(.vertical, .s4)
            .padding(.trailing, .s4)
    }
}

// MARK: - Layout

/// 하단 안전 영역을 제외한 높이다.
private enum Layout {

    static let height: CGFloat = 380
}
