import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("Notification permission error: \(error)")
            return false
        }
    }

    func scheduleDailyReviewReminder(cardCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Hora de revisar!"
        content.body = "Você tem \(cardCount) flashcard\(cardCount == 1 ? "" : "s") para revisar hoje."
        content.sound = .default
        content.badge = NSNumber(value: cardCount)

        // Schedule for 9 AM daily
        var dateComponents = DateComponents()
        dateComponents.hour = 9
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "daily-review",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func schedulePomodoroEnd(minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Pomodoro concluído!"
        content.body = "Pausa de 5 minutos. Você merece!"
        content.sound = UNNotificationSound.default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(minutes * 60),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "pomodoro-end",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleBreakEnd() {
        let content = UNMutableNotificationContent()
        content.title = "Pausa acabou!"
        content.body = "Bora voltar ao foco?"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 5 * 60, // 5 min break
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "break-end",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
