import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentSheet

/// 살까말까 댓글 시트. 50% / 100% 두 단계로 연다.
struct ShouldIBuyCommentSheet: View {

    @Bindable var viewModel: GroupHomeViewModel

    /// 시트를 연 글. 투표 상태는 그룹 홈의 최신 값을 쓴다.
    let post: ShouldIBuyPost

    /// 시트 높이 단계.
    @Binding var detent: PresentationDetent

    /// 키보드가 떠 있는 동안 중간 높이로 고정할지.
    @Binding var isLockedToMedium: Bool

    /// 입력 중인 댓글.
    @State private var text = ""

    /// 멤버만 공개로 쓸지.
    @State private var isMembersOnly = false

    /// 시트 안의 토스트 문구.
    @State private var toastMessage: String?

    /// 입력창에 포커스가 있는지.
    @FocusState private var isInputFocused: Bool

    /// 최신 글. 상세에서 투표를 바꾸면 여기도 바뀐다.
    private var currentPost: ShouldIBuyPost {
        self.viewModel.posts.first { $0.id == self.post.id } ?? self.post
    }

    private var comments: [ShouldIBuyComment] {
        self.viewModel.commentStore.comments(for: self.currentPost)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                Text("댓글")
                    .foregroundStyle(.textIconPrimaryBk)
                Text(self.viewModel.commentStore.count(for: self.currentPost), format: .number)
                    .foregroundStyle(.brand600)
            }
            .typography(.body2, weight: .semibold)
            .padding(.horizontal, .s16)
            .padding(.top, .s24)
            .padding(.bottom, .s8)
            self.list
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(.bgWt)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            self.inputBox
        }
        .onChange(of: self.isInputFocused) { _, isFocused in
            // 중간 높이에서 키보드를 올리면 시스템이 시트를 크게 바꾸면서 입력창이 튄다. 키보드가 떠 있는 동안 중간 높이로 둔다.
            self.isLockedToMedium = isFocused && self.detent == .medium
        }
        .dsToast(self.$toastMessage, bottomPadding: 120)
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Space.s20.rawValue) {
                    if self.comments.isEmpty {
                        Text("첫 댓글을 남겨보세요")
                            .typography(.body3)
                            .foregroundStyle(.textIconTertiary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, .s32)
                    }
                    ForEach(self.comments) { comment in
                        self.row(comment)
                            .id(comment.id)
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.vertical, .s12)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: self.comments.count) {
                guard let last = self.comments.last else { return }
                withAnimation {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ comment: ShouldIBuyComment) -> some View {
        switch comment.kind {
        case let .text(body):
            self.commentRow(comment, body: Text(body).foregroundStyle(.textIconPrimaryBk))
        case .privateFromOtherGroup:
            self.commentRow(
                comment,
                body: Text("다른 그룹 멤버에게만 공개된 댓글이에요").foregroundStyle(.textIconTertiary)
            )
        case let .voteChanged(from, to):
            HStack(spacing: .s6) {
                Text(comment.isMine ? "내가 투표를 바꿨어요" : "\(comment.authorName)님이 투표를 바꿨어요")
                    .typography(.caption2)
                    .foregroundStyle(.textIconSecondary)
                self.choiceTag(from)
                IconView(.chevronRight, size: .s12)
                    .foregroundStyle(.textIconTertiary)
                self.choiceTag(to)
            }
            .padding(.horizontal, .s12)
            .padding(.vertical, .s6)
            .background(.bgSecondary, in: .capsule)
            .padding(.leading, Constants.avatarSize + Space.s8.rawValue)
        }
    }

    private func commentRow(_ comment: ShouldIBuyComment, body: Text) -> some View {
        HStack(alignment: .top, spacing: .s8) {
            self.avatar(comment)
            VStack(alignment: .leading, spacing: .s4) {
                HStack(spacing: .s6) {
                    Text(comment.authorName)
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(
                            comment.kind.isPrivate ? Color.textIconTertiary : Color.textIconPrimaryBk
                        )
                    if !comment.kind.isPrivate, let choice = comment.choice {
                        self.choiceTag(choice)
                    }
                    if comment.isMembersOnly {
                        IconView(.lock, size: .s12)
                            .foregroundStyle(.textIconTertiary)
                    }
                    Spacer(minLength: 0)
                    Text(Self.relativeTime(comment.createdAt))
                        .typography(.caption2)
                        .foregroundStyle(.textIconTertiary)
                }
                .lineLimit(1)
                body
                    .typography(.body3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func avatar(_ comment: ShouldIBuyComment) -> some View {
        Group {
            if comment.kind.isPrivate {
                Circle()
                    .fill(Color.bgSecondary)
                    .overlay {
                        IconView(.lock, size: .s16)
                            .foregroundStyle(.textIconTertiary)
                    }
            } else {
                Circle()
                    .fill(Constants.avatarColors[comment.authorName] ?? Color.brand500)
                    .overlay {
                        Text(comment.isMine ? "뭉" : String(comment.authorName.prefix(1)))
                            .typography(.caption1, weight: .semibold)
                            .foregroundStyle(.textIconPrimaryWt)
                    }
            }
        }
        .frame(width: Constants.avatarSize, height: Constants.avatarSize)
    }

    /// 투표한 쪽 태그. 단품은 사 / 사지마, A/B는 A / B.
    private func choiceTag(_ choice: VoteStatus.Choice) -> some View {
        let isFirst = choice == .first
        let title: String
        let icon: Icon?
        switch self.currentPost.voteType {
        case .single:
            title = isFirst ? "사" : "사지마"
            icon = isFirst ? .like : .dislike
        case .choice:
            title = isFirst ? "A" : "B"
            icon = nil
        }
        let color = isFirst ? Color.brand600 : Constants.negativeText
        return HStack(spacing: .s2) {
            if let icon {
                IconView(icon, size: .s12)
            }
            Text(title)
                .typography(.caption3, weight: .semibold)
        }
        .foregroundStyle(color)
        .padding(.horizontal, .s6)
        .padding(.vertical, .s2)
        .background(isFirst ? Color.brand50 : Constants.negativeBackground, in: .capsule)
    }

    private var inputBox: some View {
        let canSend = !self.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return VStack(alignment: .leading, spacing: .s12) {
            TextField("댓글을 입력해주세요", text: self.$text, axis: .vertical)
                .typography(.body3)
                .lineLimit(1 ... 4)
                .focused(self.$isInputFocused)
            HStack(spacing: .s8) {
                Button {
                    self.toastMessage = "준비 중이에요"
                } label: {
                    IconView(.image, size: .s24)
                        .foregroundStyle(.textIconSecondary)
                }
                .buttonStyle(.dsPress)
                Button {
                    self.isMembersOnly.toggle()
                } label: {
                    HStack(spacing: .s4) {
                        IconView(self.isMembersOnly ? .lock : .unlock, size: .s16)
                        Text(self.isMembersOnly ? "멤버만" : "전체")
                            .typography(.caption1, weight: .medium)
                    }
                    .foregroundStyle(self.isMembersOnly ? Color.brand600 : Color.textIconSecondary)
                    .padding(.horizontal, .s12)
                    .padding(.vertical, .s6)
                    .background(self.isMembersOnly ? Color.brand50 : Color.bgWt, in: .capsule)
                    .overlay {
                        Capsule()
                            .strokeBorder(self.isMembersOnly ? Color.clear : Color.borderDefault, lineWidth: 1)
                    }
                }
                .buttonStyle(.dsPress)
                Spacer(minLength: 0)
                Button {
                    self.send()
                } label: {
                    IconView(.arrowUp, size: .s20)
                        .foregroundStyle(.textIconPrimaryWt)
                        .frame(width: Constants.sendButtonSize, height: Constants.sendButtonSize)
                        .background(canSend ? Color.brand500 : Color.bgDisabled, in: .circle)
                }
                .buttonStyle(.dsPress)
                .disabled(!canSend)
            }
        }
        .padding(.s16)
        .background(.bgSecondary, in: .rect(cornerRadius: Radius.r20))
        .padding(.horizontal, .s16)
        .padding(.top, .s8)
        .padding(.bottom, .s8)
        .background(.bgWt)
    }

    private func send() {
        let trimmed = self.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        self.viewModel.commentStore.add(
            text: trimmed,
            choice: self.currentPost.voteStatus.myChoice,
            isMembersOnly: self.isMembersOnly,
            to: self.currentPost
        )
        self.text = ""
    }

    /// "방금", "N분 전", "N시간 전", "N일 전".
    private static func relativeTime(_ date: Date) -> String {
        let minutes = Int(Date().timeIntervalSince(date) / 60)
        if minutes < 1 { return "방금" }
        if minutes < 60 { return "\(minutes)분 전" }
        if minutes < 60 * 24 { return "\(minutes / 60)시간 전" }
        return "\(minutes / (60 * 24))일 전"
    }
}

// MARK: - ShouldIBuyComment.Kind

private extension ShouldIBuyComment.Kind {

    /// 다른 그룹의 비공개 댓글인지.
    var isPrivate: Bool {
        if case .privateFromOtherGroup = self { return true }
        return false
    }
}

// MARK: - ShouldIBuyCommentSheet.Constants

private extension ShouldIBuyCommentSheet {

    enum Constants {

        static let avatarSize = 32.0

        static let sendButtonSize = 32.0

        /// DS에 없는 값. 사지마 태그 글자색.
        static let negativeText = Color(red: 229 / 255, green: 72 / 255, blue: 77 / 255)

        /// DS에 없는 값. 사지마 태그 배경색.
        static let negativeBackground = Color(red: 253 / 255, green: 236 / 255, blue: 236 / 255)

        /// 사람마다 고정 아바타 색. DS에 없는 값.
        static let avatarColors: [String: Color] = [
            "서연": Color(red: 227 / 255, green: 155 / 255, blue: 90 / 255),
            "태훈": Color(red: 91 / 255, green: 127 / 255, blue: 184 / 255),
            "윤재": Color(red: 184 / 255, green: 74 / 255, blue: 74 / 255),
            "채연": Color(red: 141 / 255, green: 111 / 255, blue: 209 / 255),
            "나": Color(red: 38 / 255, green: 121 / 255, blue: 104 / 255)
        ]
    }
}
