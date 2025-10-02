// NotificationManager.swift
import UserNotifications

struct NotificationManager {
    static func scheduleNotifications(interval: Double) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        let content = UNMutableNotificationContent()
        let selectedQuote = quotes.randomElement() ?? "Hãy sống tích cực!"
        content.title = "Châm ngôn mới!"
        content.body = selectedQuote
        content.sound = UNNotificationSound.default
        content.userInfo = ["quote": selectedQuote]
        print("Setting userInfo: \(content.userInfo)") // Debug

        let safeInterval = max(interval, 60)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: safeInterval, repeats: true)

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Lỗi lên lịch thông báo: \(error.localizedDescription)")
            } else {
                print("Thông báo đã được lên lịch với interval \(safeInterval) giây và quote: \(selectedQuote)")
            }
        }
    }
}
