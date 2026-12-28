import Observation

import GroupDomain

// MARK: - JoinChatViewModel

/// 초대코드 입력과 입장 결과만 관리한다.
@MainActor
@Observable
final class JoinChatViewModel {

    /// 초대코드로 가입하는 동작을 주입받는다.
    @ObservationIgnored private let joinGroupUseCase: any JoinGroupUseCase

    /// 하이픈과 공백을 제거한 초대코드다.
    private(set) var code = ""

    /// 입력을 바꿔야 하는 경우에만 안내 문구를 보관한다.
    private(set) var codeError: CodeError?

    enum CodeError: String {

        case invalid = "없는 초대코드예요"
        case alreadyJoined = "이미 참여 중인 채팅방이에요"
    }

    /// 거절된 코드를 수정하기 전까지 제출을 막는다.
    var invalidCode: Bool { self.codeError != nil }

    /// 입장 요청의 진행 상태와 성공한 그룹을 담는다.
    private(set) var request = ChatEntryRequest.ready

    /// 새 입장 화면은 이전 시도의 오류를 이어받지 않는다.
    init(joinGroupUseCase: any JoinGroupUseCase) {
        self.joinGroupUseCase = joinGroupUseCase
    }
}

// MARK: - 초대코드 입장

extension JoinChatViewModel {

    /// 모든 칸을 채우고 거절된 코드를 수정해야 입장할 수 있다.
    var canJoin: Bool { self.request.canSubmit && self.code.count == ChatEntryPolicy.codeLength && !self.invalidCode }

    /// 입력이 달라지면 오류를 지운다. 예를 들어 save-4821은 SAVE4821로 표시한다.
    func update(code: String) {
        let normalized = ChatEntryPolicy.normalize(code: code)
        guard self.request.canSubmit, normalized != self.code else {
            return
        }

        self.code = normalized
        self.codeError = nil
    }

    /// 존재하지 않는 코드와 네트워크 오류를 구분한다.
    func join() async {
        guard self.canJoin else {
            return
        }

        self.request = .submitting
        do {
            guard let group = try await self.joinGroupUseCase.execute(inviteCode: code) else {
                self.codeError = .invalid
                self.request = .ready
                return
            }

            self.request = .succeeded(group)
        } catch GroupJoinError.alreadyJoined {
            self.codeError = .alreadyJoined
            self.request = .ready
        } catch is CancellationError {
            self.request = .ready
        } catch {
            self.request = .failed(.join)
        }
    }

    /// 요청 실패 후 같은 코드로 재시도를 허용한다.
    func retryAfterFailure() {
        self.request.dismissFailure()
    }
}
