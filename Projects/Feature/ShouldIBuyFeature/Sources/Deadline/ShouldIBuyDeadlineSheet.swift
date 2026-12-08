import SwiftUI

// MARK: - ShouldIBuyDeadlineSheet

/// 투표의 마감 기간을 선택하는 시트입니다.
@MainActor
struct ShouldIBuyDeadlineSheet {

    /// 선택 완료 시 갱신할 투표 기간입니다.
    @Binding private var deadlineOption: ShouldIBuyDeadlineOption?

    /// 시트에서 고르고 있는 기간입니다.
    @State private var pendingDeadlineOption: ShouldIBuyDeadlineOption

    /// 마감 시트를 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 이전 기간 또는 기본 24시간을 표시합니다.
    init(deadlineOption: Binding<ShouldIBuyDeadlineOption?>) {
        self._deadlineOption = deadlineOption
        self._pendingDeadlineOption = State(initialValue: deadlineOption.wrappedValue ?? .day)
    }
}

// MARK: - View

extension ShouldIBuyDeadlineSheet: View {

    /// 마감 기간을 스크롤해서 선택합니다.
    var body: some View {
        ShouldIBuySheetFrame(title: "투표 마감시간 설정", actionTitle: "설정하기") {
            self.deadlineOption = self.pendingDeadlineOption
            self.dismiss()
        } content: {
            Picker("투표 마감 기간", selection: self.$pendingDeadlineOption) {
                ForEach(ShouldIBuyDeadlineOption.allCases, id: \.self) { deadlineOption in
                    Text(deadlineOption.label).tag(deadlineOption)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
    }
}
