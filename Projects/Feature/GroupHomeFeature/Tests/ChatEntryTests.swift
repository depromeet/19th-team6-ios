import Foundation
import Testing
import UIKit

import GroupDataProvider
import GroupDomain
@testable import GroupHomeFeature

// MARK: - ChatEntryTests

/// 생성과 입장의 입력 정책 및 저장소 반영을 확인한다.
@MainActor
struct ChatEntryTests {

    /// 빈 상태로 시작해 테스트마다 목록을 격리한다.
    private let repository = InMemoryGroupRepository(groups: [])

    /// 공백은 거절하고 사용자가 인식하는 글자 단위로 길이를 제한한다.
    @Test func nameLimit() {
        let model = CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: repository))
        model.edit(name: "  ")
        #expect(!model.canCreate)
        model.edit(name: String(repeating: "👨‍👩‍👧", count: 21))
        let original = model.name
        model.edit(name: "앞" + original)
        #expect(model.name == original)
        #expect(model.name.count == 20)
        #expect(model.canCreate)
    }

    /// 성공한 요청을 다시 실행해도 한 그룹만 만들고 기본 사진은 전송하지 않는다.
    @Test func createOnce() async throws {
        let model = CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: repository))
        model.edit(name: " 우리의 절약방 ")
        await model.create()
        await model.create()
        let groups = try await repository.fetchMyGroups()
        #expect(groups.count == 1)
        let group = try #require(model.request.group)
        #expect(group.name == "우리의 절약방")
        #expect(group.thumbnailURL == nil)
        #expect(groups.first?.id == group.id)
    }

    /// 직접 선택한 사진은 축소본으로 저장하고 기본 사진으로 돌아가면 새 요청에서 제외한다.
    @Test func selectedPhoto() async throws {
        let model = CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: repository))
        model.edit(name: "사진 테스트")
        let image = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).pngData { context in
            context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        await model.loadPhoto { image }
        let thumbnail = try #require(model.photo)
        await model.create()
        let url = try #require(model.request.group?.thumbnailURL)
        let saved = try Data(contentsOf: url)
        #expect(saved == thumbnail)
        model.restoreDefaultPhoto()
        #expect(model.photo == nil)
    }

    /// 동시에 두 경로에서 제출해도 입장 요청은 한 번만 전달한다.
    @Test func concurrentJoin() async {
        let useCase = CountingJoin()
        let model = JoinChatViewModel(joinGroupUseCase: useCase)
        model.update(code: "SAVE4821")
        async let first: Void = model.join()
        async let second: Void = model.join()
        _ = await (first, second)
        let count = await useCase.count
        #expect(count == 1)
    }

    /// 기본 사진으로 되돌리면 뒤늦게 도착한 실패도 무시한다.
    @Test func restorePhotoDuringLoad() async {
        let model = CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: repository))
        model.edit(name: "테스트")
        await model.loadPhoto {
            #expect(!model.canCreate)
            model.restoreDefaultPhoto()
            return nil
        }
        #expect(model.photo == nil)
        #expect(!model.photoFailed)
        #expect(model.canCreate)
    }

    /// 해석할 수 없는 이미지는 알림을 띄우고 기본 사진을 유지한다.
    @Test func invalidPhoto() async {
        let model = CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: repository))
        await model.loadPhoto { Data() }
        #expect(model.photoFailed)
        #expect(!model.loadingPhoto)
        model.dismissPhotoFailure()
        #expect(!model.photoFailed)
    }

    /// 잘못된 코드만 거절하고 실제 코드가 바뀌면 재입장을 허용한다.
    @Test func correctInvalidCode() async throws {
        let model = JoinChatViewModel(joinGroupUseCase: JoinGroupUseCaseImpl(repository: repository))
        model.update(code: "한글s")
        #expect(!model.canJoin)
        model.update(code: "SAVE-4812")
        await model.join()
        #expect(model.invalidCode)
        #expect(model.codeError == .invalid)
        model.update(code: "save 4812")
        #expect(!model.canJoin)
        model.update(code: " save-4821 ")
        #expect(model.canJoin)
        #expect(model.code == "SAVE4821")
        await model.join()
        let joined = try #require(model.request.group)
        let next = JoinChatViewModel(joinGroupUseCase: JoinGroupUseCaseImpl(repository: repository))
        #expect(next.code.isEmpty)
        next.update(code: model.code)
        await next.join()
        #expect(next.request.group == nil)
        #expect(next.codeError == .alreadyJoined)
        #expect(!next.canJoin)
        let groups = try await repository.fetchMyGroups()
        #expect(groups.map(\.id) == [joined.id])
    }

    /// 요청 오류는 코드 오류와 달리 입력을 수정하지 않고 재시도한다.
    @Test func retryAfterFailure() async {
        let model = JoinChatViewModel(joinGroupUseCase: FailingJoin())
        model.update(code: "SAVE4821")
        await model.join()
        #expect(model.request.hasFailed)
        #expect(!model.invalidCode)
        model.retryAfterFailure()
        #expect(model.canJoin)
        #expect(model.code == "SAVE4821")
    }
}

// MARK: - FailingJoin

/// 잘못된 코드와 다른 통신 실패를 재현한다.
private struct FailingJoin {}

// MARK: - JoinGroupUseCase

extension FailingJoin: JoinGroupUseCase {

    /// 코드와 관계없이 네트워크 오류를 던진다.
    func execute(inviteCode: String) async throws -> GroupSummary {
        throw URLError(.notConnectedToInternet)
    }
}

// MARK: - CountingJoin

/// 요청이 끝나기 전에 같은 코드가 다시 제출되는지 측정한다.
private actor CountingJoin {

    /// 저장소 호출에 해당하는 횟수다.
    private(set) var count = 0
}

// MARK: - JoinGroupUseCase

extension CountingJoin: JoinGroupUseCase {

    /// 다른 작업이 실행될 기회를 주고 유효한 그룹을 돌려준다.
    func execute(inviteCode: String) async throws -> GroupSummary {
        self.count += 1
        await Task.yield()
        return GroupSummary(id: GroupSummary.ID(1), name: "중복 확인", thumbnailURL: nil)
    }
}

extension ChatEntryTests {

    /// 이미 참여 중인 방은 다른 코드를 입력할 때까지 재시도를 막는다.
    @Test func alreadyJoined() async {
        let model = JoinChatViewModel(joinGroupUseCase: AlreadyJoined())
        model.update(code: "SAVE4821")
        await model.join()
        #expect(model.codeError == .alreadyJoined)
        #expect(!model.canJoin)
        model.update(code: "SAVE4822")
        #expect(model.codeError == nil)
        #expect(model.canJoin)
    }
}

// MARK: - AlreadyJoined

/// 코드가 유효하지만 이미 가입한 상황을 재현한다.
private struct AlreadyJoined {}

// MARK: - JoinGroupUseCase

extension AlreadyJoined: JoinGroupUseCase {

    /// 중복 가입을 알린다.
    func execute(inviteCode: String) async throws -> GroupSummary {
        throw GroupJoinError.alreadyJoined
    }
}

extension ChatEntryTests {

    @Test func unavailableConfirmationDoesNotPromptImmediateRetry() async {
        let model = CreateChatViewModel(createGroupUseCase: FailedCreation(error: .confirmationUnavailable))
        model.edit(name: "절약방")
        await model.create()
        #expect(model.request.failureMessage == ChatEntryRequest.Failure.confirmationUnavailable.rawValue)
        #expect(!model.canCreate)
        #expect(model.name == "절약방")
    }

    @Test func photoUploadFailurePreservesName() async {
        let model = CreateChatViewModel(createGroupUseCase: FailedCreation(error: .photoUploadFailed))
        model.edit(name: "절약방")
        await model.create()
        #expect(model.request.failureMessage == ChatEntryRequest.Failure.photo.rawValue)
        #expect(!model.canCreate)
        model.retryAfterFailure()
        #expect(model.canCreate)
        #expect(model.name == "절약방")
    }
}

// MARK: - FailedCreation

private struct FailedCreation: CreateGroupUseCase {

    let error: GroupCreationError

    func execute(submission: GroupSubmission) async throws -> GroupSummary {
        throw self.error
    }
}
