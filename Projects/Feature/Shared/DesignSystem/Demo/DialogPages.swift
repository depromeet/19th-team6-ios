import SwiftUI

import DesignSystem

// MARK: - AlertPage

/// popup. 확인 버튼이 일반인 것과 위험인 것을 띄워 본다.
struct AlertPage: View {

    /// 일반 확인 팝업을 띄웠는지.
    @State private var isPresentingNormal = false

    /// 위험 확인 팝업을 띄웠는지.
    @State private var isPresentingDanger = false

    /// 마지막으로 누른 확인 버튼.
    @State private var lastConfirmed = "없음"

    var body: some View {
        DemoPage {
            DemoSection(title: "popup") {
                Button("일반 확인 팝업") {
                    self.isPresentingNormal = true
                }
                .buttonStyle(.ds(.primary))
                Button("삭제 확인 팝업") {
                    self.isPresentingDanger = true
                }
                .buttonStyle(.ds(.secondary))
            }
            DemoSection(title: "마지막으로 누른 확인") {
                Text(self.lastConfirmed)
                    .typography(.body3)
            }
        }
        .dsAlert(
            isPresented: self.$isPresentingNormal,
            title: "로그아웃할까요?",
            message: "다시 로그인하면 기록을 볼 수 있어요",
            confirmTitle: "로그아웃"
        ) {
            self.lastConfirmed = "로그아웃"
            self.isPresentingNormal = false
        }
        .dsAlert(
            isPresented: self.$isPresentingDanger,
            title: "살까말까를 삭제할까요?",
            message: "공유된 방 2곳에서 모두 삭제돼요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.lastConfirmed = "삭제하기"
            self.isPresentingDanger = false
        }
    }
}

// MARK: - SheetPage

/// sheet_header, 내용에 맞춘 시트.
struct SheetPage: View {

    /// 시트를 띄웠는지.
    @State private var isPresenting = false

    /// 입력칸이 있는 긴 시트를 띄웠는지.
    @State private var isPresentingLong = false

    /// 긴 시트에 쓴 글.
    @State private var text = ""

    var body: some View {
        DemoPage {
            DemoSection(title: "sheet_header") {
                DSSheetHeader(title: "제목만", onClose: {})
                DSSheetHeader(title: "제목과 설명", message: "제목 아래에 설명이 붙어요", onClose: {})
            }
            DemoSection(title: "dsFittedSheet") {
                Button("시트 띄우기") {
                    self.isPresenting = true
                }
                .buttonStyle(.ds(.primary))
                Button("입력칸이 있는 긴 시트 띄우기") {
                    self.isPresentingLong = true
                }
                .buttonStyle(.ds(.outlined))
            }
        }
        .sheet(isPresented: self.$isPresentingLong) {
            self.longSheet
        }
        .sheet(isPresented: self.$isPresenting) {
            VStack(alignment: .leading, spacing: .s24) {
                DSSheetHeader(title: "내용에 맞춘 시트", message: "높이가 내용 높이에 맞춰져요") {
                    self.isPresenting = false
                }
                Button("닫기") {
                    self.isPresenting = false
                }
                .buttonStyle(.ds(.outlined))
            }
            .padding(.horizontal, .s16)
            .padding(.top, .s24)
            .padding(.bottom, .s8)
            .dsFittedSheet(showsDragIndicator: true)
        }
    }

    /// 키보드가 올라오면 다 들어가지 않아 스크롤되는 시트.
    private var longSheet: some View {
        VStack(alignment: .leading, spacing: .s24) {
            DSSheetHeader(title: "긴 시트", message: "키보드가 올라오면 스크롤돼요") {
                self.isPresentingLong = false
            }
            Rectangle()
                .fill(.brand200)
                .frame(height: 260)
            TextField("여러 줄 입력", text: self.$text, axis: .vertical)
                .typography(.body3)
            Button("닫기") {
                self.isPresentingLong = false
            }
            .buttonStyle(.ds(.primary))
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
        .dsFittedSheet()
    }
}

#Preview("알럿") {
    AlertPage()
}

#Preview("시트") {
    SheetPage()
}
