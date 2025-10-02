import SwiftUI
import UserNotifications

@main
struct QuoteNotifierApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Yêu cầu quyền thông báo
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Quyền thông báo đã được cấp")
                // Lên lịch thông báo mặc định khi khởi động
                let interval = UserDefaults.standard.double(forKey: "notificationInterval") > 0 ? UserDefaults.standard.double(forKey: "notificationInterval") : 60
                NotificationManager.scheduleNotifications(interval: interval)
            } else if let error = error {
                print("Lỗi khi yêu cầu quyền thông báo: \(error)")
            }
        }
        // Đặt delegate để xử lý thông báo
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // Xử lý khi nhấn vào thông báo
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        print("didReceive userInfo: \(userInfo)")
        if let quote = userInfo["quote"] as? String {
            print("Sending ShowQuote with quote: \(quote)")
            UserDefaults.standard.set(quote, forKey: "lastQuote")
            NotificationCenter.default.post(name: NSNotification.Name("ShowQuote"), object: nil, userInfo: ["quote": quote])
        } else {
            print("No valid quote in userInfo")
        }
        completionHandler()
    }

    // Xử lý thông báo khi ứng dụng ở foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        print("willPresent userInfo: \(userInfo)")
        if let quote = userInfo["quote"] as? String {
            print("Sending ShowQuote with quote: \(quote)")
            UserDefaults.standard.set(quote, forKey: "lastQuote")
            NotificationCenter.default.post(name: NSNotification.Name("ShowQuote"), object: nil, userInfo: ["quote": quote])
        } else {
            print("No valid quote in userInfo")
        }
        completionHandler([.banner, .sound, .badge])
    }
}
