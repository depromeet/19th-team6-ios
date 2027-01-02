import Foundation

// MARK: - SignUpCompletionRecord

/// 지금 로그인한 회원이 가입을 마쳤는지 기기에 기록한다. 토큰만으로는 가입하다 그만둔 회원인지 알 수 없다.
/// 앱을 지우면 함께 지워진다. Keychain의 토큰은 남지만 이 기록이 없어서, 다시 설치하면 로그인부터 시작한다.
public struct SignUpCompletionRecord: Sendable {

    /// 기록할 `UserDefaults`의 이름이다. `nil`이면 앱의 기본 저장소를 쓴다.
    private let suiteName: String?

    /// 테스트에서만 `suiteName`을 넘겨 앱의 기록과 나눈다.
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    /// 가입을 마쳤는지. 기록이 없으면 마치지 않은 것으로 본다.
    var isCompleted: Bool {
        UserDefaults(suiteName: self.suiteName)?.bool(forKey: Self.key) ?? false
    }

    /// 로그인하거나 가입을 마쳤을 때 바꾼다.
    func update(isCompleted: Bool) {
        UserDefaults(suiteName: self.suiteName)?.set(isCompleted, forKey: Self.key)
    }

    /// 기록을 구분하는 이름이다.
    private static let key = "isSignUpCompleted"
}
