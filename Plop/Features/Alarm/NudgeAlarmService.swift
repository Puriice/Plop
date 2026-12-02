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

    func scheduleNudge(in seconds: TimeInterval) async throws {
        cancelNudge()

        let alert = AlarmPresentation.Alert(title: "Time to wrap up?")
        let attributes = AlarmAttributes<NudgeAlarmMetadata>(
            presentation: AlarmPresentation(alert: alert),
            tintColor: Theme.Colors.mintDeep
        )

        let id = UUID()
        _ = try await manager.schedule(
            id: id,
            configuration: .timer(
                duration: seconds,
                attributes: attributes,
                stopIntent: OpenNudgeIntent(alarmID: id.uuidString)
            )
        )
        nudgeID = id
    }

    func cancelNudge() {
        guard let nudgeID else { return }

        try? manager.cancel(id: nudgeID)
        self.nudgeID = nil
    }
}
