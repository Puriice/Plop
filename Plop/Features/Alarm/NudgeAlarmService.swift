//
//  NudgeAlarmService.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//
import AlarmKit
import SwiftUI

nonisolated struct NudgeAlarmMetadata: AlarmMetadata {}

@Observable
final class NudgeAlarmService: NudgeAlarmManager {
    private static let nudgeAlarmIDKey = "alarm.nudge.id"
    private static let title: [LocalizedStringResource] = [
        "Time to wrap up?",
        "Still going?",
        "%@ in",
        "Gentle nudge"
    ]
    
    static let snoozedAtKey = "alarm.nudge.snoozedAt"

    private let manager: AlarmManager
    private let defaults: UserDefaults

    init(manager: AlarmManager = .shared, defaults: UserDefaults = .standard) {
        self.manager = manager
        self.defaults = defaults
    }

    /// Persisted so the nudge can still be cancelled after a relaunch.
    private var nudgeID: Alarm.ID? {
        get {
            defaults.string(forKey: Self.nudgeAlarmIDKey).flatMap(UUID.init)
        }
        set {
            defaults.set(newValue?.uuidString, forKey: Self.nudgeAlarmIDKey)
        }
    }

    func requestAlarmPermissions() async throws {
        switch manager.authorizationState {
        case .notDetermined:
            let state = try await manager.requestAuthorization()
            if state != .authorized {
                throw NotificationError.permissionReject
            }
        case .denied:
            throw NotificationError.permissionDenied
        case .authorized:
            return
        @unknown default:
            throw NotificationError.unknown
        }
    }

    func isAuthorized() -> Bool {
        manager.authorizationState == .authorized
    }

    func scheduleNudge(
        in seconds: TimeInterval,
        snoozeDuration: TimeInterval
    ) async throws {
        cancelNudge()

        let alert = AlarmPresentation.Alert(
            title: NudgeAlarmService.title.randomElement()!,
            secondaryButton: AlarmButton(
                text: "Snooze",
                textColor: .white,
                systemImageName: "zzz"
            ),
            secondaryButtonBehavior: .custom
        )
        let attributes = AlarmAttributes<NudgeAlarmMetadata>(
            presentation: AlarmPresentation(alert: alert),
            tintColor: Theme.Colors.mintDeep
        )

        let id = UUID()
        _ = try await manager.schedule(
            id: id,
            configuration: .init(
                countdownDuration: .init(
                    preAlert: seconds,
                    postAlert: snoozeDuration
                ),
                attributes: attributes,
                stopIntent: OpenNudgeIntent(alarmID: id.uuidString),
                secondaryIntent: SnoozeNudgeIntent(alarmID: id.uuidString)
            )
        )
        nudgeID = id
    }

    func cancelNudge() {
        defaults.removeObject(forKey: Self.snoozedAtKey)

        guard let nudgeID else { return }

        try? manager.cancel(id: nudgeID)
        self.nudgeID = nil
    }

    func takeSnoozedAt() -> Date? {
        defer { defaults.removeObject(forKey: Self.snoozedAtKey) }

        return defaults.object(forKey: Self.snoozedAtKey) as? Date
    }
}
