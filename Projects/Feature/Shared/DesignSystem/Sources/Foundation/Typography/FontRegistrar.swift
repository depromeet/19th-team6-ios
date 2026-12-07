import CoreText
import Foundation

/// 모듈 번들의 Pretendard 폰트를 앱 프로세스에 등록한다.
/// 앱의 Info.plist(`UIAppFonts`)를 고치지 않아도 되도록 DS가 처음 글꼴을 쓸 때 한 번만 등록한다.
enum FontRegistrar {

    /// 처음 읽을 때 한 번만 등록을 실행한다. `static let`은 스레드 안전하게 한 번만 초기화된다.
    static let registerIfNeeded: Void = {
        let urls = Bundle.module.urls(forResourcesWithExtension: "otf", subdirectory: nil) ?? []
        assert(!urls.isEmpty, "DesignSystem 번들에서 폰트 파일을 찾지 못했습니다.")
        for url in urls {
            var error: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
                // 이미 등록된 경우(데모 앱과 미리보기 재실행 등)는 실패로 보지 않는다.
                let cfError = error?.takeRetainedValue()
                let code = cfError.map { CFErrorGetCode($0) } ?? 0
                if code != CTFontManagerError.alreadyRegistered.rawValue {
                    assertionFailure("폰트 등록 실패: \(url.lastPathComponent) \(String(describing: cfError))")
                }
            }
        }
    }()
}
