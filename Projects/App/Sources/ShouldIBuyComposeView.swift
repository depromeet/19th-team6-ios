import ImageIO
import PhotosUI
import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDataProvider
import ShouldIBuyDomain

// MARK: - ShouldIBuyComposeView

struct ShouldIBuyComposeView: View {

    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    @State private var voteType: VoteType = .single
    @State private var pendingVoteType: VoteType?
    @State private var optionA = Option()
    @State private var optionB = Option()
    @State private var draftLink = ""
    @State private var title = ""
    @State private var reason = ""
    @State private var price = ""
    @State private var link = ""
    @State private var photo: Data?
    @State private var deadline: Deadline?
    @State private var draftDeadline: Deadline = .oneDay
    @State private var groupIDs: Set<GroupSummary.ID> = []
    @State private var draftGroupIDs: Set<GroupSummary.ID> = []
    @State private var publishesToCommunity = false
    @State private var draftPublishesToCommunity = false
    @State private var photoPreview: PhotoSlot?
    @State private var loadingPhotos: Set<PhotoSlot> = []
    @State private var activeSheet: SelectionSheet?
    @State private var isShowingAudience = false
    @State private var isSubmitting = false

    let groups: [GroupSummary]
    let submit: ([ShouldIBuyPost]) async -> Void

    private static let author = InMemoryShouldIBuyPostRepository.samplePosts.first(where: \.isMine)?.author
        ?? ShouldIBuyPost.Author(id: "user-me", nickname: "뭉치", profileImageURL: nil)

    private enum VoteType: String, CaseIterable {

        case single = "살까 말까"
        case comparison = "뭐 살까"
    }

    private struct Option {

        var price = ""
        var link = ""
        var photo: Data?

        var product: ShouldIBuyPost.Product? {
            guard let amount = Int(self.price), amount > 0 else { return nil }
            let link = self.link.trimmingCharacters(in: .whitespacesAndNewlines)
            return .init(imageURL: nil, price: amount, link: link.isEmpty ? nil : link, imageData: self.photo)
        }
    }

    private enum Side: String {

        case a = "A"
        case b = "B"
    }

    private enum PhotoSlot: String, Identifiable {

        case single = "사진"
        case a = "A"
        case b = "B"

        var id: Self { self }
    }

    private enum Field: Hashable {

        case title, reason, price, optionPrice(Side)
    }

    private enum SelectionSheet: Hashable, Identifiable {

        case deadline, link(Side?)
        var id: Self { self }

        var height: CGFloat {
            switch self {
            case .deadline: 382
            case .link: 232
            }
        }
    }

    private enum Deadline: Int, CaseIterable {

        case oneWeek = 168
        case threeDays = 72
        case oneDay = 24
        case twelveHours = 12
        case sixHours = 6

        var label: String {
            switch self {
            case .oneWeek: "일주일"
            case .threeDays: "3일"
            default: "\(self.rawValue)시간"
            }
        }
    }

    private var trimmedTitle: String {
        self.title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmit: Bool {
        !self.trimmedTitle.isEmpty && self.postVoteType != nil
            && self.deadline != nil && !self.destinations.isEmpty && self.loadingPhotos.isEmpty && !self.isSubmitting
    }

    private var selectedGroups: [GroupSummary] {
        self.groups.filter { self.groupIDs.contains($0.id) }
    }

    private var destinations: [(id: String, name: String)] {
        var destinations = self.selectedGroups.map { (id: $0.id, name: $0.name) }
        if self.publishesToCommunity {
            destinations.append((id: "community", name: "커뮤니티"))
        }
        return destinations
    }

    private var audienceTitle: String {
        let groupNames = self.selectedGroups.map(\.name)
        let groupTitle = groupNames.first.map { first in
            groupNames.count == 1 ? first : "\(first) 외 \(groupNames.count - 1)개"
        }
        if self.publishesToCommunity {
            return groupTitle.map { "\($0), 커뮤니티" } ?? "커뮤니티"
        }
        return groupTitle ?? "공개범위 선택"
    }

    private var postVoteType: ShouldIBuyPost.VoteType? {
        switch self.voteType {
        case .single:
            return Option(price: self.price, link: self.link, photo: self.photo).product
                .map(ShouldIBuyPost.VoteType.single)
        case .comparison:
            guard let optionA = self.optionA.product, let optionB = self.optionB.product else { return nil }
            return .choice(optionA: optionA, optionB: optionB)
        }
    }

    private func displayedPrice(_ price: Binding<String>) -> Binding<String> {
        Binding {
            guard let amount = Int(price.wrappedValue) else { return "" }
            return amount.formatted(.number.locale(Locale(identifier: "ko_KR")))
        } set: { value in
            let digits = value.filter { "0123456789".contains($0) }
            if digits.isEmpty || Int(digits) != nil {
                price.wrappedValue = digits
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                IconButton(.chevronLeft, accessibilityLabel: "뒤로") { self.dismiss() }
                    .disabled(self.isSubmitting)
                Spacer()
            }
            .padding(.horizontal, .s4)
            .frame(height: 54)
            .background { self.composeHeaderBackground }

            ScrollView {
                ReceiptCard {
                    self.receiptHeader
                    self.receiptBody
                    if self.voteType == .single {
                        self.receiptDetails
                    } else {
                        self.comparisonOptions
                        self.audienceRow
                            .padding(.horizontal, .s20)
                            .padding(.top, .s8)
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.bottom, .s16)
            }
            .scrollDismissesKeyboard(.interactively)

            Button("투표 올리기", action: self.publish)
                .buttonStyle(.ds(.primary))
                .disabled(!self.canSubmit)
                .padding(.horizontal, .s16)
                .padding(.top, .s24)
                .padding(.bottom, .s8)
                .background { self.composeFooterBackground }
        }
        .foregroundStyle(.textIconPrimaryBk)
        .background {
            ZStack(alignment: .top) {
                Color.bgPrimary
                LinearGradient(
                    colors: [Color.brand500.opacity(0.14), Color.brand500.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 240)
            }
            .ignoresSafeArea()
        }
        .tint(.brand500)
        .accessibilityHidden(self.pendingVoteType != nil || self.isShowingAudience)
        .overlay {
            if self.isShowingAudience {
                self.audienceOverlay
            }
        }
        .overlay {
            if let target = self.pendingVoteType {
                self.switchWarning(target)
            }
        }
        .sheet(item: self.$activeSheet) { sheet in
            Group {
                switch sheet {
                case .deadline: self.deadlineSheet
                case let .link(side): self.linkSheet(side)
                }
            }
            .presentationDetents([.height(sheet.height), .large])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(24)
            .presentationBackground(Color.bgWt)
        }
        .fullScreenCover(item: self.$photoPreview) { slot in
            self.photoViewer(startingAt: slot)
        }
    }

    private var composeHeaderBackground: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: .bgPrimary, location: 0),
                    .init(color: Color.bgPrimary.opacity(0.97), location: 0.60),
                    .init(color: Color.bgPrimary.opacity(0.80), location: 0.85),
                    .init(color: Color.bgPrimary.opacity(0), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            LinearGradient(
                stops: [
                    .init(color: Color.brand500.opacity(0.14), location: 0),
                    .init(color: Color.brand500.opacity(0.06), location: 0.85),
                    .init(color: Color.brand500.opacity(0), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea(edges: .top)
    }

    private var composeFooterBackground: some View {
        LinearGradient(
            stops: [
                .init(color: Color.bgPrimary.opacity(0), location: 0),
                .init(color: .bgPrimary, location: 0.40),
                .init(color: .bgPrimary, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.borderSubtle)
                .frame(height: 1)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var receiptHeader: some View {
        VStack(spacing: .s16) {
            SegmentedControl(
                selection: Binding(
                    get: { self.voteType },
                    set: self.selectVoteType
                ),
                options: VoteType.allCases,
                size: .large
            ) { $0.rawValue }
                .disabled(self.isSubmitting)

            HStack(spacing: .s12) {
                self.thumbnail(Self.author.profileImageURL, size: 40)
                Text(Self.author.nickname)
                    .typography(.body3, weight: .semibold)

                Spacer(minLength: 0)
                Button {
                    self.focusedField = nil
                    self.draftDeadline = self.deadline ?? .oneDay
                    self.activeSheet = .deadline
                } label: {
                    HStack(spacing: .s6) {
                        Text(self.deadline.map { "\($0.label) 뒤 마감" } ?? "투표 마감시간 설정")
                            .typography(.caption1, weight: .medium)
                            .foregroundStyle(self.deadline == nil ? Color.textIconSecondary : .textIconPrimaryBk)
                        IconView(self.deadline == nil ? .plusCircle : .chevronRight, size: .s20)
                            .foregroundStyle(.textIconSecondary)
                    }
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.dsPress)
            }
        }
        .padding(.horizontal, .s20)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }

    private var receiptBody: some View {
        VStack(alignment: .leading, spacing: .s12) {
            TextField(
                "제목을 입력해주세요",
                text: self.$title,
                prompt: Text("제목을 입력해주세요").foregroundStyle(.textIconTertiary)
            )
            .typography(.body1, weight: .semibold)
            .focused(self.$focusedField, equals: .title)
            .submitLabel(.next)
            .onSubmit { self.focusedField = .reason }
            .onChange(of: self.title) { _, newValue in
                if newValue.count > 30 { self.title = String(newValue.prefix(30)) }
            }

            TextField(
                "고민되는 내용을 입력해주세요",
                text: self.$reason,
                prompt: Text("고민되는 내용을 입력해주세요").foregroundStyle(.textIconTertiary),
                axis: .vertical
            )
            .typography(.body3)
            .lineLimit(1 ... 4)
            .focused(self.$focusedField, equals: .reason)
            .frame(minHeight: 96, alignment: .topLeading)
            .onChange(of: self.reason) { _, newValue in
                if newValue.count > 200 { self.reason = String(newValue.prefix(200)) }
            }

            HStack(alignment: .bottom) {
                if self.voteType == .single {
                    self.photoCell(self.$photo, slot: .single, width: 72, height: 72)
                }

                Spacer()
                Text("\(self.reason.count)/200자")
                    .typography(.caption2, weight: .medium)
                    .foregroundStyle(.textIconTertiary)
            }
        }
        .padding(.horizontal, .s20)
        .padding(.vertical, .s8)
    }

    private var receiptDetails: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                TextField(
                    "가격",
                    text: self.displayedPrice(self.$price),
                    prompt: Text("0").foregroundStyle(.textIconTertiary)
                )
                .keyboardType(.numberPad)
                .focused(self.$focusedField, equals: .price)
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: 14)
                Text("원")
                    .foregroundStyle(self.price.isEmpty ? Color.textIconTertiary : .textIconPrimaryBk)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .typography(.title3, weight: .semibold)
            .frame(height: 56)
            .contentShape(Rectangle())
            .onTapGesture { self.focusedField = .price }

            self.rule

            Button {
                self.focusedField = nil
                self.draftLink = self.link
                self.activeSheet = .link(nil)
            } label: {
                HStack(spacing: .s8) {
                    IconView(.link, size: .s20)
                        .foregroundStyle(.textIconTertiary)
                    Text(self.link.isEmpty ? "링크를 넣어주세요 (선택)" : self.link)
                        .typography(.body3, weight: .medium)
                        .foregroundStyle(self.link.isEmpty ? Color.textIconTertiary : .textIconPrimaryBk)
                        .lineLimit(1)
                    Spacer()
                }
                .frame(height: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.dsPress)

            self.rule

            self.audienceRow
        }
        .padding(.horizontal, .s20)
        .padding(.vertical, .s8)
    }

    private var audienceRow: some View {
        Button {
            self.focusedField = nil
            self.draftGroupIDs = self.groupIDs
            self.draftPublishesToCommunity = self.publishesToCommunity
            self.isShowingAudience = true
        } label: {
            HStack(spacing: .s8) {
                IconView(.share, size: .s20)
                    .foregroundStyle(.textIconSecondary)
                Text(self.audienceTitle)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(self.destinations.isEmpty ? Color.textIconSecondary : .textIconPrimaryBk)
                Spacer()
                IconView(.chevronRight, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
            .frame(height: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPress)
    }

    private var comparisonOptions: some View {
        HStack(alignment: .top, spacing: .s8) {
            self.optionColumn(.a, option: self.$optionA)
            self.optionColumn(.b, option: self.$optionB)
        }
        .padding(.horizontal, .s20)
        .padding(.vertical, .s8)
    }

    private func photoCell(
        _ photo: Binding<Data?>,
        slot: PhotoSlot,
        width: CGFloat? = nil,
        height: CGFloat
    ) -> some View {
        ComposePhotoCell(
            photo: photo,
            width: width,
            height: height,
            label: slot == .single ? "사진" : "선택지 \(slot.rawValue) 사진",
            loadingChanged: { isLoading in
                if isLoading {
                    self.loadingPhotos.insert(slot)
                } else {
                    self.loadingPhotos.remove(slot)
                }
            },
            showPreview: {
                self.focusedField = nil
                self.photoPreview = slot
            }
        )
    }

    private func photoViewer(startingAt slot: PhotoSlot) -> some View {
        let photos: [(PhotoSlot, Data?)] = self.voteType == .single
            ? [(.single, self.photo)]
            : [(.a, self.optionA.photo), (.b, self.optionB.photo)]
        return ComposePhotoViewer(
            photos: photos.compactMap { slot, data in
                guard let data, let image = UIImage(data: data) else { return nil }
                return .init(id: slot.rawValue, image: image)
            },
            selection: slot.rawValue,
            close: { self.photoPreview = nil }
        )
    }

    private func optionColumn(_ side: Side, option: Binding<Option>) -> some View {
        VStack(alignment: .leading, spacing: .s8) {
            self.photoCell(option.photo, slot: side == .a ? .a : .b, height: 104)
                .overlay(alignment: .topLeading) {
                    Text(side.rawValue)
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryWt)
                        .frame(width: 28, height: 28)
                        .background(.textIconPrimaryBk, in: .circle)
                        .padding(.s8)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

            HStack(spacing: 0) {
                TextField("\(side.rawValue) 가격", text: self.displayedPrice(option.price),
                          prompt: Text("0").foregroundStyle(.textIconTertiary))
                    .keyboardType(.numberPad)
                    .focused(self.$focusedField, equals: .optionPrice(side))
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(minWidth: 10)
                Text("원")
                    .foregroundStyle(option.wrappedValue.price.isEmpty ? Color.textIconTertiary : .textIconPrimaryBk)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .typography(.body3, weight: .semibold)
            .contentShape(Rectangle())
            .onTapGesture { self.focusedField = .optionPrice(side) }

            Button {
                self.focusedField = nil
                self.draftLink = option.wrappedValue.link
                self.activeSheet = .link(side)
            } label: {
                HStack(spacing: .s4) {
                    IconView(.link, size: .s16)
                    Text(option.wrappedValue.link.isEmpty ? "링크 추가" : option.wrappedValue.link)
                        .lineLimit(1)
                }
                .typography(.caption1, weight: .medium)
                .foregroundStyle(option.wrappedValue.link.isEmpty ? Color.textIconSecondary : .textIconPrimaryBk)
                .padding(.horizontal, .s12)
                .frame(height: 36)
                .background(.bgPrimary, in: .capsule)
            }
            .buttonStyle(.dsPress)
            .accessibilityLabel("선택지 \(side.rawValue) 링크")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func linkSheet(_ side: Side?) -> some View {
        let link = self.draftLink.trimmingCharacters(in: .whitespacesAndNewlines)
        return VStack(spacing: .s16) {
            self.sheetHeader("링크 추가")
            TextField("상품 링크를 붙여넣어주세요", text: self.$draftLink)
                .keyboardType(.URL)
                .textContentType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, .s16)
                .frame(height: 56)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.r12)
                        .strokeBorder(.borderDefault)
                        .allowsHitTesting(false)
                }
            Button("추가하기") {
                switch side {
                case .a: self.optionA.link = link
                case .b: self.optionB.link = link
                case nil: self.link = link
                }
                self.activeSheet = nil
            }
            .buttonStyle(.ds(.primary))
            .disabled(ShouldIBuyPost.Product.webURL(for: link) == nil)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }

    private func selectVoteType(_ target: VoteType) {
        guard target != self.voteType else { return }
        let hasDraft = !self.title.isEmpty || !self.reason.isEmpty || !self.price.isEmpty
            || !self.link.isEmpty || self.photo != nil || !self.destinations.isEmpty || self.deadline != nil
            || !self.optionA.price.isEmpty || !self.optionA.link.isEmpty || self.optionA.photo != nil
            || !self.optionB.price.isEmpty || !self.optionB.link.isEmpty || self.optionB.photo != nil

        self.focusedField = nil
        if hasDraft {
            self.pendingVoteType = target
        } else {
            self.voteType = target
        }
    }

    private func switchWarning(_ target: VoteType) -> some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: .s8) {
                Text("'\(target.rawValue)'로 바꿀까요?")
                    .typography(.body1, weight: .semibold)
                    .accessibilityAddTraits(.isHeader)
                Text("지금까지 쓴 내용이 모두 지워져요")
                    .typography(.body3)
                    .foregroundStyle(.textIconSecondary)

                HStack(spacing: .s8) {
                    Button("취소") { self.pendingVoteType = nil }
                        .buttonStyle(.ds(.secondary))
                    Button("바꾸기") {
                        self.title = ""
                        self.reason = ""
                        self.price = ""
                        self.link = ""
                        self.photo = nil
                        self.optionA = Option()
                        self.optionB = Option()
                        self.deadline = nil
                        self.groupIDs = []
                        self.publishesToCommunity = false
                        self.voteType = target
                        self.pendingVoteType = nil
                    }
                    .buttonStyle(.ds(.primary))
                }
                .padding(.top, .s8)
            }
            .padding(.s20)
            .frame(maxWidth: 338)
            .background(.bgWt, in: .rect(cornerRadius: Radius.r24))
            .padding(.horizontal, .s24)
            .accessibilityAddTraits(.isModal)
        }
    }

    private var deadlineSheet: some View {
        VStack(spacing: 0) {
            self.sheetHeader("투표 마감시간 설정")
            Spacer(minLength: Space.s8.rawValue)
            Picker("투표 마감시간", selection: self.$draftDeadline) {
                ForEach(Deadline.allCases, id: \.self) { option in
                    Text(option.label)
                        .typography(.body3, weight: .medium)
                        .tag(option)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 200)
            .clipped()
            Spacer(minLength: Space.s8.rawValue)
            Button("설정하기") {
                self.deadline = self.draftDeadline
                self.activeSheet = nil
            }
            .buttonStyle(.ds(.primary))
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }

    private var audienceOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture { self.isShowingAudience = false }
                    .accessibilityHidden(true)

                self.groupSheet
                    .frame(height: min(474, geometry.size.height))
                    .frame(maxWidth: .infinity)
                    .background {
                        UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                            .fill(.bgWt)
                            .ignoresSafeArea(edges: .bottom)
                    }
                    .accessibilityAddTraits(.isModal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }

    private var groupSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            self.sheetHeader("공개범위 선택") { self.isShowingAudience = false }
            Text("여러 그룹을 고르면 그룹마다 따로 올라가요")
                .typography(.caption1)
                .foregroundStyle(.textIconSecondary)

            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        ForEach(self.groups) { group in
                            self.groupRow(group)
                        }
                    }
                    .padding(.vertical, .s16)

                    self.rule
                    self.communityRow
                        .padding(.vertical, .s16)
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)

            Button("선택 완료") {
                self.groupIDs = self.draftGroupIDs
                self.publishesToCommunity = self.draftPublishesToCommunity
                self.isShowingAudience = false
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.draftGroupIDs.isEmpty && !self.draftPublishesToCommunity)
            .padding(.top, .s8)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }

    private var communityRow: some View {
        Toggle(isOn: self.$draftPublishesToCommunity) {
            VStack(alignment: .leading, spacing: .s4) {
                Text("커뮤니티에도 올리기")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text("익명의 사람들도 보고 투표할 수 있어요")
                    .typography(.caption2)
                    .foregroundStyle(.textIconTertiary)
            }
        }
        .toggleStyle(.dsSwitch)
    }

    private func groupRow(_ group: GroupSummary) -> some View {
        let members = self.members(in: group)
        return Toggle(isOn: Binding(
            get: { self.draftGroupIDs.contains(group.id) },
            set: { isSelected in
                if isSelected {
                    self.draftGroupIDs.insert(group.id)
                } else {
                    self.draftGroupIDs.remove(group.id)
                }
            }
        )) {
            HStack(spacing: .s12) {
                self.thumbnail(group.thumbnailURL, size: 48)
                VStack(alignment: .leading, spacing: .s4) {
                    HStack(spacing: .s4) {
                        Text(group.name)
                            .foregroundStyle(.textIconPrimaryBk)
                        if !members.isEmpty {
                            Text("\(members.count + 1)")
                                .foregroundStyle(.textIconTertiary)
                        }
                    }
                    .typography(.body3, weight: .semibold)

                    if !members.isEmpty {
                        Text(members.joined(separator: ", "))
                            .typography(.caption1)
                            .foregroundStyle(.textIconSecondary)
                    }
                }
                Spacer()
            }
            .frame(minHeight: 64)
            .environment(\.layoutDirection, .leftToRight)
        }
        .toggleStyle(.dsCheckBox)
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func members(in group: GroupSummary) -> [String] {
        switch group.id {
        case "group-0": ["서연", "태훈", "윤재"]
        case "group-1": ["채연", "민수"]
        case "group-2": ["서연", "지호", "하늘", "준"]
        default: []
        }
    }

    private func sheetHeader(_ title: String, close: (() -> Void)? = nil) -> some View {
        HStack {
            Text(title)
                .typography(.body2, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            IconButton(.close, size: .small, accessibilityLabel: "닫기") {
                if let close { close() } else { self.activeSheet = nil }
            }
        }
        .frame(height: 48)
    }

    private var rule: some View {
        Rectangle()
            .fill(.borderSubtle)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func thumbnail(_ url: URL?, size: CGFloat) -> some View {
        Color.bgSecondary.overlay {
            if let url, url.isFileURL, let image = UIImage(contentsOfFile: url.path) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                IconView(.person, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }

    private func publish() {
        guard self.canSubmit, let deadline = self.deadline,
              let postVoteType = self.postVoteType else { return }

        self.isSubmitting = true
        self.focusedField = nil
        let closesAt = Date().addingTimeInterval(Double(deadline.rawValue) * 3600)
        let posts = self.destinations.map { destination in
            ShouldIBuyPost(
                id: UUID().uuidString,
                author: Self.author,
                groupID: destination.id,
                groupName: destination.name,
                commentCount: 0,
                voteType: postVoteType,
                title: self.trimmedTitle,
                content: self.reason.trimmingCharacters(in: .whitespacesAndNewlines),
                voteStatus: .init(firstCount: 0, secondCount: 0),
                isMine: true,
                deadline: closesAt
            )
        }

        Task {
            await self.submit(posts)
            self.dismiss()
        }
    }
}

// MARK: - ComposePhotoCell

private struct ComposePhotoCell: View {

    @Binding var photo: Data?
    let width: CGFloat?
    let height: CGFloat
    let label: String
    let loadingChanged: (Bool) -> Void
    let showPreview: () -> Void

    @State private var item: PhotosPickerItem?
    @State private var showsLoadError = false

    var body: some View {
        Color.bgPrimary
            .frame(maxWidth: self.width ?? .infinity)
            .frame(height: self.height)
            .overlay {
                if let photo = self.photo, let image = UIImage(data: photo) {
                    Button(action: self.showPreview) {
                        GeometryReader { geometry in
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        }
                    }
                    .buttonStyle(.dsPress)
                    .accessibilityLabel("\(self.label) 크게 보기")
                } else if self.item != nil {
                    ProgressView()
                        .accessibilityLabel("사진 불러오는 중")
                } else {
                    PhotosPicker(selection: self.$item, matching: .images) {
                        IconView(.cameraFill, size: .s24)
                            .foregroundStyle(.textIconTertiary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.dsPress)
                    .accessibilityLabel("\(self.label) 추가")
                }
            }
            .clipShape(.rect(cornerRadius: 16))
            .overlay(alignment: .topTrailing) {
                if self.photo != nil {
                    Button {
                        self.item = nil
                        self.photo = nil
                    } label: {
                        IconView(.close, size: .s16)
                            .foregroundStyle(.textIconSecondary)
                            .frame(width: 24, height: 24)
                            .background(.bgTertiary, in: .circle)
                    }
                    .buttonStyle(.dsPress)
                    .offset(x: 4, y: -4)
                    .accessibilityLabel("\(self.label) 삭제")
                }
            }
            .onChange(of: self.item) { _, item in
                self.loadingChanged(item != nil)
            }
            .onDisappear { self.loadingChanged(false) }
            .task(id: self.item) {
                guard let item = self.item else { return }
                let data = await Self.loadPhoto(item)
                guard !Task.isCancelled, self.item == item else { return }
                self.photo = data
                self.showsLoadError = data == nil
                self.item = nil
            }
            .alert("사진을 불러오지 못했어요", isPresented: self.$showsLoadError) {
                Button("확인", role: .cancel) {}
            }
    }

    private nonisolated static func loadPhoto(_ item: PhotosPickerItem) async -> Data? {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceCreateThumbnailWithTransform: true,
                  kCGImageSourceThumbnailMaxPixelSize: 1400
              ] as CFDictionary) else { return nil }
        return UIImage(cgImage: thumbnail).jpegData(compressionQuality: 0.86)
    }
}

// MARK: - ComposePhotoViewer

private struct ComposePhotoViewer: View {

    struct Photo: Identifiable {

        let id: String
        let image: UIImage
    }

    let photos: [Photo]
    @State var selection: String
    let close: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            TabView(selection: self.$selection) {
                ForEach(self.photos) { photo in
                    Image(uiImage: photo.image)
                        .resizable()
                        .scaledToFit()
                        .tag(photo.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: self.photos.count > 1 ? .always : .never))

            Text(self.selection)
                .typography(.body3, weight: .semibold)
                .frame(height: 44)
            HStack {
                Button(action: self.close) {
                    IconView(.close, size: .s24)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.dsPress)
                .accessibilityLabel("사진 닫기")
                Spacer()
            }
            .padding(.horizontal, .s4)
        }
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
    }
}
