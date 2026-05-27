import Foundation
import UserNotifications

protocol NotificationScheduling {
    func requestAuthorization() async
}

struct NotificationService: NotificationScheduling {
    func requestAuthorization() async {
        do {
            _ = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            // Push notifications are optional in the demo build.
        }
    }
}
