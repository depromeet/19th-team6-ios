import Foundation

// MARK: - AppServer

/// 앱이 붙는 서버의 주소.
enum AppServer {

    /// 모든 API 경로가 붙는 서버 주소. 디버그 빌드와 릴리즈 빌드가 붙을 서버를 따로 정한다.
    nonisolated static var baseURL: URL {
        #if DEBUG
            // TODO: 개발 서버가 생기면 디버그 빌드는 개발 서버 주소로 바꾼다.
            URL(string: "https://sago-moongchi.com")!
        #else
            URL(string: "https://sago-moongchi.com")!
        #endif
    }
}
