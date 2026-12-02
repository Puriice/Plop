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
    private static let remindAtNotificationID = "notification.remindAt"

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

    private func scheduleNotificationAt(
        id: String,
        date: Date,
        repeats: Bool = false,
        title: String,
        body: String
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.interruptionLevel = .passive

        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: date
        )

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

    func scheduleReminder(remindAt: Date) async throws {
        try await scheduleNotificationAt(
            id: NotificationService.remindAtNotificationID,
            date: remindAt,
            repeats: true,
            title: "Quick check-in",
            body: "Nothing recorded today. That's fine, just checking."
        )
    }
    
    func cancelReminder() {
        cancelPendingNotification(ids: [NotificationService.remindAtNotificationID])
    }
}
