import Foundation
import SwiftUI
import UIKit

// MARK: - ShouldIBuyComposeView

/// 단품 및 비교 투표를 작성하고 등록하는 화면입니다.
@MainActor
public struct ShouldIBuyComposeView {

    /// 작성 화면에서 여는 보조 화면입니다.
    fileprivate enum Sheet: String {

        /// 단품 상품의 링크 입력입니다.
        case singleProductLink

        /// 비교 상품 A의 링크 입력입니다.
        case productALink

        /// 비교 상품 B의 링크 입력입니다.
        case productBLink

        /// 게시 대상을 고릅니다.
        case audience

        /// 투표 기간을 고릅니다.
        case deadline
    }

    /// 사진 확대 화면에 표시할 사진입니다.
    fileprivate struct PhotoPreview {

        /// 확대 화면의 식별자입니다.
        let id = UUID()

        /// 확대 화면에 표시할 사진과 비교 항목 이름입니다.
        let photos: [(label: String?, image: UIImage)]

        /// 처음 표시할 사진의 위치입니다.
        let initialIndex: Int
    }

    /// 작성 상태와 이벤트를 관리합니다.
    @State private var viewModel: ShouldIBuyComposeViewModel

    /// 사용자가 게시할 수 있는 그룹입니다.
    private let groups: [ShouldIBuyAudienceGroup]

    /// 작성자 이름입니다.
    private let authorName: String

    /// 작성 화면에 표시할 작성자의 리소스 이미지 이름입니다.
    private let authorImageName: String?

    /// 그룹 식별자별 커버 이미지의 리소스 이름입니다.
    private let groupImageNames: [String: String]

    /// 작성 화면을 닫습니다.
    @Environment(\.dismiss) private var dismiss

    /// 키보드를 닫을 수 있도록 제목의 입력 포커스를 관리합니다.
    @FocusState private var isTitleFocused: Bool

    /// 키보드를 닫을 수 있도록 본문의 입력 포커스를 관리합니다.
    @FocusState private var isBodyFocused: Bool

    /// 키보드를 닫을 수 있도록 가격의 입력 포커스를 관리합니다.
    @FocusState private var focusedPriceField: String?

    /// 현재 열린 시트입니다.
    @State private var sheet: Sheet?

    /// 확대 표시 중인 사진입니다.
    @State private var preview: PhotoPreview?

    /// Figma 작성 화면의 주요 동작 색상입니다.
    private let actionColor = Color("ShouldIBuyAction")

    /// Figma 작성 화면의 배경색입니다.
    private let pageColor = Color("ShouldIBuyPage")

    /// 시스템 내비게이션에 표시할 작성 화면을 만듭니다.
    public init(
        viewModel: ShouldIBuyComposeViewModel,
        groups: [ShouldIBuyAudienceGroup],
        authorName: String,
        authorImageName: String? = nil,
        groupImageNames: [String: String] = [:]
    ) {
        self
            ._viewModel =
            State(initialValue: viewModel)
        self.groups = groups
        self.authorName = authorName
        self.authorImageName = authorImageName
        self.groupImageNames = groupImageNames
    }
}

// MARK: - View

extension ShouldIBuyComposeView: View {

    /// 영수증 형태의 투표 작성 폼과 하단 등록 버튼입니다.
    public var body: some View {
        ScrollView {
            self.receipt
                .id(self.viewModel.pollDraftID)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(alignment: .top) {
            LinearGradient(
                colors: [Color("ShouldIBuyPageTop"), self.pageColor],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: self.backButtonDidTap) {
                    Image("ShouldIBuyBack")
                }
                .accessibilityLabel("뒤로")
                .disabled(self.viewModel.isRegisteringPoll || self.viewModel.pendingPollFormat != nil)
                .accessibilityHidden(self.viewModel.pendingPollFormat != nil)
            }
        }
        .safeAreaInset(edge: .bottom) {
            self.pollRegistrationBar
        }
        .allowsHitTesting(self.viewModel.pendingPollFormat == nil)
        .accessibilityHidden(self.viewModel.pendingPollFormat != nil)
        .overlay {
            if let pendingPollFormat = self.viewModel.pendingPollFormat {
                self.pollFormatChangePopup(for: pendingPollFormat)
            }
        }
        .interactiveDismissDisabled(self.viewModel.isRegisteringPoll || self.viewModel.pendingPollFormat != nil)
        .sheet(item: self.$sheet) { sheet in
            self.sheetContent(sheet)
                .tint(self.actionColor)
        }
        .fullScreenCover(item: self.$preview) { preview in
            self.photoPreview(preview)
        }
        .alert(item: self.$viewModel.notice) { notice in
            Alert(title: Text(notice.message), dismissButton: .default(Text("확인")) {
                if notice == .saved {
                    self.dismiss()
                }
            })
        }
        .tint(self.actionColor)
    }

    /// 작성 정보와 상품 정보를 담는 카드입니다.
    private var receipt: some View {
        VStack(spacing: 0) {
            VStack(spacing: 16) {
                self.pollFormatPicker
                self.authorRow
            }
            .padding(16)
            self.perforation
            self.descriptionFields
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            self.perforation
            self.productFields
                .padding(.horizontal, 20)
                .padding(.top, 16)
            if self.viewModel.pollDraft.pollFormat == .productComparison {
                self.perforation
                    .padding(.top, 8)
            } else {
                Divider()
                    .padding(.horizontal, 20)
            }
            self.audienceButton
                .padding(20)
        }
        .background(Color(uiColor: .systemBackground), in: ReceiptPaperShape())
        .compositingGroup()
        .shadow(color: .black.opacity(0.09), radius: 6, y: 4)
        .disabled(self.viewModel.isRegisteringPoll)
    }

    /// 단품과 비교 형식을 선택하는 토글입니다.
    private var pollFormatPicker: some View {
        HStack(spacing: 0) {
            ForEach(ShouldIBuyPollFormat.allCases, id: \.self) { pollFormat in
                Button {
                    self.pollFormatButtonDidTap(pollFormat)
                } label: {
                    Text(pollFormat.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(self.viewModel.pollDraft.pollFormat == pollFormat ? Color.primary : Color
                            .secondary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background {
                            if self.viewModel.pollDraft.pollFormat == pollFormat {
                                Capsule()
                                    .fill(Color(uiColor: .systemBackground))
                                    .shadow(color: .black.opacity(0.07), radius: 2, y: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(self.viewModel.pollDraft.pollFormat == pollFormat ? .isSelected : [])
            }
        }
        .padding(4)
        .background(.quaternary, in: Capsule())
    }

    /// 선택한 유형을 뷰 모델에 전달하고 입력 포커스를 해제합니다.
    private func pollFormatButtonDidTap(_ pollFormat: ShouldIBuyPollFormat) {
        guard self.viewModel.pollDraft.pollFormat != pollFormat else { return }
        self.isTitleFocused = false
        self.isBodyFocused = false
        self.focusedPriceField = nil
        self.viewModel.pollFormatButtonDidTap(pollFormat)
    }

    /// 현재 작성 화면을 어둡게 하고 가운데에 유형 전환 경고를 표시합니다.
    private func pollFormatChangePopup(for pollFormat: ShouldIBuyPollFormat) -> some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("'\(pollFormat.title)'로 바꿀까요?")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text("지금까지 쓴 내용이 모두 지워져요")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    Button(action: self.viewModel.cancelPollFormatChangeButtonDidTap) {
                        Text("취소")
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
                    }
                    Button(action: self.viewModel.confirmPollFormatChangeButtonDidTap) {
                        Text("바꾸기")
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(self.actionColor, in: Capsule())
                    }
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.plain)
            }
            .padding(20)
            .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 24))
            .frame(maxWidth: 402)
            .padding(.horizontal, 32)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, self.viewModel.cancelPollFormatChangeButtonDidTap)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 작성자와 마감시간 설정을 표시합니다.
    private var authorRow: some View {
        HStack(spacing: 10) {
            if let authorImageName = self.authorImageName {
                Image(authorImageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityHidden(true)
            }
            Text(self.authorName)
                .font(.subheadline.weight(.semibold))
            Spacer()
            Button {
                self.sheet = .deadline
            } label: {
                HStack(spacing: 4) {
                    if let deadlineOption = self.viewModel.pollDraft.selectedDeadlineOption {
                        Text("\(deadlineOption.label) 뒤 마감")
                        Image("ShouldIBuyChevron")
                    } else {
                        Text("투표 마감시간 설정")
                        Image("ShouldIBuyAddDeadline")
                    }
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }

    /// 제목, 본문, 글자 수와 단품 사진을 입력합니다.
    private var descriptionFields: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("제목을 입력해주세요", text: self.$viewModel.pollDraft.pollTitle, axis: .vertical)
                .font(.title3.weight(.semibold))
                .accessibilityLabel("투표 제목")
                .focused(self.$isTitleFocused)
            ZStack(alignment: .topLeading) {
                if self.viewModel.pollDraft.pollDescription.isEmpty {
                    Text("고민되는 내용을 입력해주세요")
                        .foregroundStyle(.tertiary)
                        .padding(.top, 7)
                        .padding(.leading, 5)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
                TextEditor(text: self.$viewModel.pollDescriptionText)
                    .scrollContentBackground(.hidden)
                    .background(.clear)
                    .frame(minHeight: 92)
                    .accessibilityLabel("고민되는 내용")
                    .focused(self.$isBodyFocused)
            }
            .font(.subheadline)
            HStack(alignment: .bottom) {
                if self.viewModel.pollDraft.pollFormat == .singleProduct {
                    self.photoField(
                        photo: self.$viewModel.pollDraft.singleProductInput.photoData,
                        label: nil,
                        photoSlot: .singleProduct,
                        height: 72
                    )
                    .frame(width: 72)
                }
                Spacer()
                Text(
                    "\(self.viewModel.pollDraft.pollDescription.count.formatted())/\(ShouldIBuyComposePolicy.pollDescriptionLimit.formatted())자"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    /// 상품 입력과 공개범위 설정을 표시합니다.
    private var productFields: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch self.viewModel.pollDraft.pollFormat {
            case .singleProduct:
                self.priceField(self.$viewModel.pollDraft.singleProductInput.priceInWon, label: "상품 가격")
                Divider()
                self.linkButton(
                    productURL: self.viewModel.pollDraft.singleProductInput.productURL,
                    sheet: .singleProductLink,
                    prompt: "링크를 넣어주세요 (선택)"
                )
                .padding(.bottom, 12)
            case .productComparison:
                HStack(alignment: .top, spacing: 8) {
                    self.comparisonProductFields(
                        self.$viewModel.pollDraft.productAInput,
                        label: "A",
                        photoSlot: .productA,
                        sheet: .productALink
                    )
                    self.comparisonProductFields(
                        self.$viewModel.pollDraft.productBInput,
                        label: "B",
                        photoSlot: .productB,
                        sheet: .productBLink
                    )
                }
            }
        }
    }

    /// 공개범위 시트를 여는 버튼입니다.
    private var audienceButton: some View {
        Button {
            self.sheet = .audience
        } label: {
            HStack {
                Image("ShouldIBuyShare")
                Text(self.audienceLabel)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image("ShouldIBuyChevron")
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .foregroundStyle(.primary)
        .buttonStyle(.plain)
    }

    /// 비교 투표에서 사진, 가격, 링크를 편집하는 상품 칸입니다.
    private func comparisonProductFields(
        _ productInput: Binding<ShouldIBuyProductInput>,
        label: String,
        photoSlot: ShouldIBuyProductPhotoSlot,
        sheet: Sheet
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            self.photoField(photo: productInput.photoData, label: label, photoSlot: photoSlot, height: 104)
            self.priceField(productInput.priceInWon, label: "상품 \(label) 가격")
            self.linkButton(productURL: productInput.wrappedValue.productURL, sheet: sheet, prompt: "링크 추가")
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(.quaternary, in: Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 원 단위 가격을 표시하고 숫자로 편집합니다.
    private func priceField(_ productPrice: Binding<Int?>, label: String) -> some View {
        let locale = Locale(identifier: "ko_KR")
        let currency = IntegerFormatStyle<Int>.Currency(code: "KRW").locale(locale)
        let amount = IntegerFormatStyle<Int>.number.locale(locale).grouping(.automatic)
        let text = Binding(
            get: {
                guard let price = productPrice.wrappedValue else { return "" }
                if self.focusedPriceField == label {
                    return price.formatted(.number.grouping(.never))
                }
                return "\(price.formatted(amount))원"
            },
            set: { input in
                if input.isEmpty {
                    productPrice.wrappedValue = nil
                } else if let price = try? currency.parseStrategy.parse(input), price >= 0 {
                    productPrice.wrappedValue = price
                }
            }
        )
        return TextField("\(0.formatted(amount))원", text: text)
            .keyboardType(.numberPad)
            .font(self.viewModel.pollDraft.pollFormat == .singleProduct ? .title2.weight(.bold) : .subheadline
                .weight(.semibold))
            .accessibilityLabel(label)
            .focused(self.$focusedPriceField, equals: label)
    }

    /// 선택한 사진을 확대하거나 사진 선택 화면을 엽니다.
    private func photoField(
        photo: Binding<Data?>,
        label: String?,
        photoSlot: ShouldIBuyProductPhotoSlot,
        height: CGFloat
    ) -> some View {
        let pollDraftID = self.viewModel.pollDraftID
        let currentPhoto = Binding(
            get: { photo.wrappedValue },
            set: { value in
                guard self.viewModel.pollDraftID == pollDraftID else { return }
                photo.wrappedValue = value
            }
        )
        return ShouldIBuyPhotoField(photo: currentPhoto, label: label, height: height) { isLoading in
            self.viewModel.photoLoadingDidChange(isLoading, photoSlot: photoSlot, pollDraftID: pollDraftID)
        } onPreview: { image in
            self.presentPhotoPreview(image, label: label)
        } onFailure: {
            self.viewModel.photoLoadingDidFail(pollDraftID: pollDraftID)
        }
    }

    /// 링크 입력 시트를 여는 버튼입니다.
    private func linkButton(productURL: URL?, sheet: Sheet, prompt: String) -> some View {
        Button {
            self.sheet = sheet
        } label: {
            HStack(spacing: 6) {
                Image("ShouldIBuyLink")
                Text(productURL?.absoluteString ?? prompt)
                    .lineLimit(1)
            }
            .font(.subheadline)
            .foregroundStyle(productURL == nil ? Color.secondary : Color.primary)
        }
        .buttonStyle(.plain)
    }

    /// 공개범위 버튼에 표시할 선택 요약입니다.
    private var audienceLabel: String {
        let names = self.groups.filter { self.viewModel.pollDraft.selectedGroupIDs.contains($0.id) }.map(\.name)
            + (self.viewModel.pollDraft.sharesToCommunity ? ["커뮤니티"] : [])
        guard let first = names.first else { return "공개범위 선택" }
        return names.count == 1 ? first : "\(first) 외 \((names.count - 1).formatted())개"
    }

    /// 점선과 영수증 양쪽의 절취 홈을 표시합니다.
    private var perforation: some View {
        GeometryReader { geometry in
            let centerY = geometry.size.height / 2
            let width = geometry.size.width

            Path { path in
                path.move(to: CGPoint(x: 16, y: centerY))
                path.addLine(to: CGPoint(x: width - 16, y: centerY))
            }
            .stroke(.secondary.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5, 3]))

            Circle()
                .fill(.black)
                .frame(width: 20, height: 20)
                .position(x: 0, y: centerY)
                .blendMode(.destinationOut)

            Circle()
                .fill(.black)
                .frame(width: 20, height: 20)
                .position(x: width, y: centerY)
                .blendMode(.destinationOut)
        }
        .frame(height: 20)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// 작성 화면에서 돌아갑니다.
    private func backButtonDidTap() {
        self.dismiss()
    }

    /// 투표를 등록하는 하단 영역입니다.
    private var pollRegistrationBar: some View {
        let canRegisterPoll = self.viewModel.canRegisterPoll
        return Button(action: self.registerPollButtonDidTap) {
            Group {
                if self.viewModel.isRegisteringPoll {
                    ProgressView().tint(.white)
                } else {
                    Text("투표 올리기").font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(canRegisterPoll ? self.actionColor : Color(uiColor: .systemGray3), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!canRegisterPoll)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(self.pageColor)
    }

    /// 등록 버튼의 입력을 비동기 뷰 모델 액션에 연결합니다.
    private func registerPollButtonDidTap() {
        Task {
            await self.viewModel.registerPollButtonDidTap()
        }
    }

    /// 작성 폼 위에 띄울 시트입니다.
    @ViewBuilder private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .singleProductLink:
            ShouldIBuyProductLinkSheet(productURL: self.$viewModel.pollDraft.singleProductInput.productURL)
        case .productALink:
            ShouldIBuyProductLinkSheet(productURL: self.$viewModel.pollDraft.productAInput.productURL)
        case .productBLink:
            ShouldIBuyProductLinkSheet(productURL: self.$viewModel.pollDraft.productBInput.productURL)
        case .audience:
            ShouldIBuyAudienceSheet(
                groups: self.groups,
                groupImageNames: self.groupImageNames,
                selectedGroupIDs: self.$viewModel.pollDraft.selectedGroupIDs,
                sharesToCommunity: self.$viewModel.pollDraft.sharesToCommunity
            )
            .presentationDetents([.height(500), .large])
        case .deadline:
            ShouldIBuyDeadlineSheet(deadlineOption: self.$viewModel.pollDraft.selectedDeadlineOption)
                .presentationDetents([.height(390), .large])
        }
    }

    /// 단품 사진 또는 A/B 상품 사진을 고른 항목부터 표시합니다.
    private func presentPhotoPreview(_ image: UIImage, label: String?) {
        guard label != nil else {
            self.preview = PhotoPreview(photos: [(nil, image)], initialIndex: 0)
            return
        }
        let candidates = [
            ("A", self.viewModel.pollDraft.productAInput.photoData),
            ("B", self.viewModel.pollDraft.productBInput.photoData)
        ]
        let photos: [(label: String?, image: UIImage)] = candidates.compactMap { candidate in
            guard let data = candidate.1, let photo = UIImage(data: data) else { return nil }
            return (candidate.0, photo)
        }
        let index = photos.firstIndex { $0.label == label } ?? 0
        self.preview = PhotoPreview(photos: photos, initialIndex: index)
    }

    /// 선택한 사진을 확대해서 표시하는 화면입니다.
    private func photoPreview(_ preview: PhotoPreview) -> some View {
        ShouldIBuyPhotoPreview(
            photos: preview.photos,
            initialIndex: preview.initialIndex,
            onClose: { self.preview = nil }
        )
    }
}

// MARK: - ReceiptPaperShape

/// 둥근 위쪽 모서리와 하단 절취 홈이 있는 영수증 배경입니다.
private struct ReceiptPaperShape {}

// MARK: - Shape

extension ReceiptPaperShape: Shape {

    /// 카드 크기에 맞춰 영수증 외곽선을 그립니다.
    func path(in rect: CGRect) -> Path {
        let corner = min(24, rect.width / 2, rect.height / 2)
        let notchRadius = min(7, rect.width / 2, rect.height / 2)
        let notchPitch: CGFloat = 27
        let notchEdgeInset: CGFloat = 23
        let notchCount = 1 + Int(max(0, rect.width - 2 * notchEdgeInset) / notchPitch)
        let firstNotchX = rect.midX - CGFloat(notchCount - 1) * notchPitch / 2
        let circleControl = notchRadius * 0.55228475

        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + corner))
            path.addQuadCurve(
                to: CGPoint(x: rect.minX + corner, y: rect.minY),
                control: CGPoint(x: rect.minX, y: rect.minY)
            )
            path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.minY))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.minY + corner),
                control: CGPoint(x: rect.maxX, y: rect.minY)
            )
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))

            for index in (0 ..< notchCount).reversed() {
                let centerX = firstNotchX + CGFloat(index) * notchPitch
                let bottomY = rect.maxY
                let topY = bottomY - notchRadius

                path.addLine(to: CGPoint(x: centerX + notchRadius, y: bottomY))
                path.addCurve(
                    to: CGPoint(x: centerX, y: topY),
                    control1: CGPoint(x: centerX + notchRadius, y: bottomY - circleControl),
                    control2: CGPoint(x: centerX + circleControl, y: topY)
                )
                path.addCurve(
                    to: CGPoint(x: centerX - notchRadius, y: bottomY),
                    control1: CGPoint(x: centerX - circleControl, y: topY),
                    control2: CGPoint(x: centerX - notchRadius, y: bottomY - circleControl)
                )
            }
            path.closeSubpath()
        }
    }
}

// MARK: - ShouldIBuyComposeView.Sheet + Identifiable

extension ShouldIBuyComposeView.Sheet: Identifiable {

    /// 시트 식별자입니다.
    var id: String { self.rawValue }
}

// MARK: - ShouldIBuyComposeView.PhotoPreview + Identifiable

extension ShouldIBuyComposeView.PhotoPreview: Identifiable {}
