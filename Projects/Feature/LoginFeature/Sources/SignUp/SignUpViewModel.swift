import Observation

import FeatureUtils
import UserDomain

// MARK: - SignUpViewModel

/// 신규 회원의 약관 선택부터 이름 등록까지 한 번의 가입을 관리한다.
///
/// ```swift
/// SignUpViewModel(
///     signUpUseCase: SignUpUseCaseImpl(signUpRepository: signUpRepository, loginRepository: loginRepository),
///     fetchServiceDocumentUseCase: FetchServiceDocumentUseCaseImpl(repository: documentRepository)
/// )
/// ```
@MainActor
@Observable
public final class SignUpViewModel {

    /// 가입 요청이 어디까지 갔는지. 지금 보이는 화면은 `LoginFlowView`가 따로 관리한다.
    /// 제출 중에는 입력과 뒤로 가기를 막고, 완료되면 서버가 반환한 이름을 사용한다.
    /// 이미 가입된 계정에 저장된 값이 방금 제출한 값과 다르면 `alreadyRegistered`에서 확인을 기다린다.
    enum SubmissionState: Equatable {

        case idle
        case submitting
        case failed(SignUpError)
        case alreadyRegistered(SignUpRegistration)
        case completed(String)
    }

    /// 입력을 고치거나 다시 제출할 수 있는지를 결정한다.
    private(set) var submissionState = SubmissionState.idle
    /// 같은 시도에서는 화면을 이동해도 유지한다.
    private(set) var draft = SignUpDraft()
    /// 열어 본 문서의 상태. 아직 열지 않은 문서는 없다.
    private var documents: [ServiceDocument.Kind: LoadState<ServiceDocument>] = [:]
    /// 제출한 이름을 등록한다.
    @ObservationIgnored private let signUpUseCase: any SignUpUseCase
    /// 약관과 처리방침의 전문을 조회한다.
    @ObservationIgnored private let fetchServiceDocumentUseCase: any FetchServiceDocumentUseCase

    /// 가입 화면을 여는 쪽에서 실행할 유스케이스를 받는다.
    public init(signUpUseCase: any SignUpUseCase, fetchServiceDocumentUseCase: any FetchServiceDocumentUseCase) {
        self.signUpUseCase = signUpUseCase
        self.fetchServiceDocumentUseCase = fetchServiceDocumentUseCase
    }
}

// MARK: - 약관 동의

extension SignUpViewModel {

    /// 표시된 항목만 일괄 선택하거나 모두 해제한다.
    func agreeToAll(_ enabled: Bool) {
        guard self.canEdit else {
            return
        }

        self.draft.consents = enabled ? SignUpPolicy.displayedConsents : []
        self.submissionState = .idle
    }

    /// 사용자가 직접 선택한 항목만 변경한다.
    func setConsent(_ consent: SignUpConsent, enabled: Bool) {
        guard self.canEdit, SignUpPolicy.displayedConsents.contains(consent) else {
            return
        }

        if enabled { self.draft.consents.insert(consent) } else { self.draft.consents.remove(consent) }
        self.submissionState = .idle
    }
}

// MARK: - 문서 열람

extension SignUpViewModel {

    /// 문서를 불러온 상태. 아직 불러오지 않았으면 로딩 중으로 본다.
    func documentState(for kind: ServiceDocument.Kind) -> LoadState<ServiceDocument> {
        self.documents[kind] ?? .loading
    }

    /// 전문을 불러온다. 이미 받은 문서는 다시 조회하지 않는다.
    func loadDocument(_ kind: ServiceDocument.Kind) async {
        guard self.documentState(for: kind).value == nil else {
            return
        }

        self.documents[kind, default: .loading].startLoading()
        do {
            let document = try await self.fetchServiceDocumentUseCase.execute(kind)
            self.documents[kind, default: .loading].receive(document)
        } catch {
            // 불러오는 중에 닫은 것은 실패가 아니라서 다음에 열 때 처음부터 불러온다.
            guard !Task.isCancelled else {
                return
            }

            self.documents[kind]?.fail()
        }
    }
}

// MARK: - 이름 등록

extension SignUpViewModel {

    /// 다음 버튼과 키보드가 같은 조건을 사용한다.
    var canSubmit: Bool { self.canEdit && self.draft.submission != nil }

    /// 동의와 이름을 고칠 수 있는지. 실패한 뒤에도 고치거나 같은 값으로 재시도할 수 있다.
    var canEdit: Bool {
        switch self.submissionState {
        case .idle, .failed(.invalidSubmission), .failed(.disconnected), .failed(.unavailable):
            true
        default:
            false
        }
    }

    /// 이름을 다시 입력하면 이전 요청 오류를 지운다.
    func edit(name: String) {
        guard self.canEdit else {
            return
        }

        self.draft.name = name
        self.submissionState = .idle
    }

    /// 첫 대기 지점 전에 제출 상태로 바꿔 연속 입력을 막는다.
    func submit() async {
        guard self.canEdit, let submission = self.draft.submission else {
            return
        }

        self.submissionState = .submitting
        do {
            switch try await self.signUpUseCase.execute(submission) {
            case let .completed(registration):
                self.submissionState = .completed(registration.name)
            case let .alreadyRegistered(registration):
                self.submissionState = .alreadyRegistered(registration)
            }
        } catch is CancellationError {
            self.submissionState = .idle
        } catch let error as SignUpError {
            self.submissionState = .failed(error)
        } catch {
            self.submissionState = .failed(.unavailable)
        }
    }

    /// 기존 가입 정보를 확인한 뒤 그 이름으로 가입을 마친다.
    func acceptExistingRegistration() {
        guard case let .alreadyRegistered(registration) = self.submissionState else {
            return
        }

        self.submissionState = .completed(registration.name)
    }
}
