import Foundation
import Observation
import UserNotifications

// MARK: - LocalNotifications

/// 서버 없이 앱이 직접 띄우는 알림. 앱이 켜져 있을 때도 배너로 보여 준다.
@Observable
final class LocalNotifications: NSObject {

    /// 앱 전체에서 같이 쓰는 한 벌.
    static let shared = LocalNotifications()

    /// 사용자가 탭한 알림의 방 식별자. 받은 쪽이 화면을 옮긴 뒤 `nil`로 되돌린다.
    var tappedRoomID: String?

    /// 사용자가 누른 알림의 살까말까 글 식별자. 화면이 열고 나서 `nil`로 돌린다.
    var tappedPostID: String?

    /// `userInfo`에 글 식별자를 담는 키.
    private nonisolated static let postIDKey = "postID"

    /// `userInfo`에 방 식별자를 담는 키.
    private nonisolated static let roomIDKey = "roomID"

    override private init() {
        super.init()
    }

    /// 알림 센터의 delegate를 맡는다. 앱이 켜지기 전에 불러야 탭을 놓치지 않는다.
    func install() {
        UNUserNotificationCenter.current().delegate = self
    }

    /// 알림 권한을 묻는다. 이미 답했으면 팝업 없이 지나간다.
    func requestAuthorization() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// 알림을 띄운다. `delay`가 0이면 바로 띄운다.
    func notify(title: String, body: String, roomID: String? = nil, postID: String? = nil, delay: TimeInterval = 0) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var userInfo: [String: String] = [:]
        userInfo[Self.roomIDKey] = roomID
        userInfo[Self.postIDKey] = postID
        content.userInfo = userInfo

        let trigger = delay > 0 ? UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false) : nil
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension LocalNotifications: UNUserNotificationCenterDelegate {

    /// 앱이 켜져 있어도 배너와 소리를 보여 준다.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    /// 탭한 알림의 방 식별자를 넘긴다.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        let roomID = userInfo[Self.roomIDKey] as? String
        let postID = userInfo[Self.postIDKey] as? String
        await MainActor.run {
            self.tappedRoomID = roomID
            self.tappedPostID = postID
        }
    }
}
