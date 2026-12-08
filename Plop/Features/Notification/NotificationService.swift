//
//  NotificationService.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 28/11/2569 BE.
//
import Foundation
import UserNotifications

@Observable
final class NotificationService: NotificationManager {
    /// Used by the single daily repeating reminder before per-weekday reminders.
    private static let legacyRemindAtNotificationID = "notification.remindAt"
    private static let messages: [(title: String, body: String)] = [
        (title: "Daily check-in", body: "Nothing logged today yet. Add a visit if you missed one."),
        (title: "Quick check-in", body: "Did you forget to log one today? It only takes a few seconds."),
        (title: "Your day in Plop", body: "No visits logged today. Tap to add one."),
        (title: "A quiet reminder", body: "Nothing recorded today. That's fine, just checking."),
    ]

    nonisolated private static func remindAtNotificationID(weekday: Int) -> String {
        "notification.remindAt.weekday.\(weekday)"
    }

    private let current: UserNotificationCenter

    init(current: UserNotificationCenter = UNUserNotificationCenter.current()) {
        self.current = current
    }

    func requestNotificationPermissions() async throws {
        switch await current.authorizationStatus() {
        case .notDetermined:
            let granted = try await current.requestAuthorization(options: [
                .alert, .sound, .badge,
            ])
            if !granted {
                throw NotificationError.permissionReject
            }
        case .denied:
            throw NotificationError.permissionDenied
        case .authorized, .provisional, .ephemeral:
            return
        @unknown default:
            throw NotificationError.unknown
        }
    }

    func isAuthorized() async -> Bool {
        return switch await current.authorizationStatus() {
        case .authorized, .provisional, .ephemeral:
            true
        default:
            false
        }
    }

    private func scheduleNotification(
        id: String,
        matching components: DateComponents,
        repeats: Bool = false,
        title: String,
        body: String
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.interruptionLevel = .passive

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: repeats
        )
        let request = UNNotificationRequest(
            identifier: id,
            content: content,
            trigger: trigger
        )

        try await current.add(request)
    }

    private func cancelPendingNotification(ids: [String]) {
        current.removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// Schedules one weekly repeating reminder per weekday, so a single day can be skipped
    /// while the others keep firing even if the app is never opened again.
    func scheduleReminder(remindAt: Date, skipToday: Bool) async throws {
        cancelReminder()

        let calendar = Calendar.current
        let time = calendar.dateComponents([.hour, .minute], from: remindAt)
        let today = calendar.component(.weekday, from: .now)

        for weekday in 1...7 {
            if skipToday && weekday == today { continue }

            var components = DateComponents()
            components.weekday = weekday
            components.hour = time.hour
            components.minute = time.minute
            
            
            let message = NotificationService.messages.randomElement()!
            
            try await scheduleNotification(
                id: NotificationService.remindAtNotificationID(weekday: weekday),
                matching: components,
                repeats: true,
                title: message.title,
                body: message.body
            )
        }
    }

    func cancelReminder() {
        cancelPendingNotification(
            ids: (1...7).map(NotificationService.remindAtNotificationID(weekday:))
                + [NotificationService.legacyRemindAtNotificationID]
        )
    }
}
