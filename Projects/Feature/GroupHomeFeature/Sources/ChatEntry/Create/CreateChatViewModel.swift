import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import GroupDomain

// MARK: - CreateChatViewModel

/// 새 그룹을 만들 때 입력한 이름과 사진을 관리한다.
@MainActor
@Observable
public final class CreateChatViewModel {

    /// 그룹 생성에 필요한 동작을 주입받는다.
    @ObservationIgnored private let createGroupUseCase: any CreateGroupUseCase

    /// 입력창과 글자 수 표시가 함께 읽는 이름이다.
    private(set) var name = ""

    /// 선택한 사진의 축소본이다. 기본 캐릭터를 쓰면 nil이다.
    private(set) var photo: Data?

    /// 사진을 교체하는 동안 이전 사진이 제출되는 것을 막는다.
    private(set) var loadingPhoto = false

    /// 사진을 읽지 못했을 때 기존 사진을 유지한 채 안내한다.
    private(set) var photoFailed = false

    /// 생성 요청이 끝나면 결과를 화면에 전달한다.
    private(set) var request = ChatEntryRequest.ready

    /// 이전 사진이 늦게 도착해 최신 선택을 덮어쓰지 않게 한다.
    @ObservationIgnored private var photoRevision = 0

    /// 새 화면을 열 때마다 빈 입력으로 시작한다.
    public init(createGroupUseCase: any CreateGroupUseCase) {
        self.createGroupUseCase = createGroupUseCase
    }
}

// MARK: - 이름 입력

extension CreateChatViewModel {

    func edit(name: String) {
        self.name = TextInputLimit.apply(name, previous: self.name, limit: ChatEntryPolicy.nameLimit)
    }
}

// MARK: - 사진 선택

extension CreateChatViewModel {

    /// 선택한 사진을 읽고 가장 최근에 선택한 축소본만 반영한다.
    func loadPhoto(_ load: () async throws -> Data?) async {
        self.photoRevision += 1
        let revision = self.photoRevision
        self.loadingPhoto = true
        self.photoFailed = false
        let data = try? await load()
        let thumbnail: Data? = if let data, !Task.isCancelled, revision == photoRevision {
            await PhotoThumbnail.jpeg(from: data, maximumPixelSize: 512)
        } else {
            nil
        }
        guard revision == self.photoRevision else {
            return
        }

        self.loadingPhoto = false
        guard !Task.isCancelled else {
            return
        }

        guard let thumbnail else {
            self.photoFailed = true
            return
        }

        self.photo = thumbnail
    }

    /// 진행 중인 선택도 무효화하고 기본 캐릭터로 돌아간다.
    func restoreDefaultPhoto() {
        self.photoRevision += 1
        self.loadingPhoto = false
        self.photoFailed = false
        self.photo = nil
    }

    /// 사진 오류를 확인한 뒤 안내를 닫는다.
    func dismissPhotoFailure() {
        self.photoFailed = false
    }
}

// MARK: - 그룹 생성

extension CreateChatViewModel {

    /// 이름이 유효하고 사진 편집이 끝나야 생성할 수 있다.
    var canCreate: Bool {
        self.request.canSubmit && !self.loadingPhoto && self.submission != nil
    }

    private var submission: GroupSubmission? { GroupSubmission(name: self.name, photo: self.photo) }

    /// 이름과 선택한 사진으로 그룹을 한 번만 만든다.
    func create() async {
        guard self.canCreate, let submission else { return }

        self.request = .submitting
        do {
            self.request = try await .succeeded(self.createGroupUseCase.execute(submission: submission))
        } catch GroupCreationError.photoUploadFailed {
            self.request = .failed(.photo)
        } catch GroupCreationError.confirmationUnavailable {
            self.request = .failed(.confirmationUnavailable)
        } catch is CancellationError {
            self.request = .ready
        } catch {
            self.request = .failed(.create)
        }
    }

    /// 실패한 입력을 보존해 다시 제출할 수 있게 한다.
    func retryAfterFailure() {
        self.request.dismissFailure()
    }
}
