//
//  Timer.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 23/11/2569 BE.
//

import Foundation
import SwiftData
import UserNotifications

@Observable
final class TimerService {
    private static let nudgeNotificationID = "notification.nudge"
    
    private struct State: Codable {
        var startedAt: Date
        var pausedAt: Date?
        var totalPaused: TimeInterval = 0
    }

    private var state: State? {
        didSet { save() }
    }

    private let defaults: UserDefaults
    private let settings: SettingService
    private let notifications: NotificationService
    private static let storageKey = "timer.state"

    init(
        defaults: UserDefaults = .standard,
        settings: SettingService = SettingService(),
        notifications: NotificationService = NotificationService()
    ) {
        self.defaults = defaults
        self.settings = settings
        self.state = Self.load(from: defaults)
        self.notifications = notifications
    }
    
    var isNudgeOn: Bool {
        settings.isNudgeOn
    }

    var isRunning: Bool {
        state != nil
    }

    var isPaused: Bool {
        state?.pausedAt != nil
    }

    var startedAt: Date? {
        state?.startedAt
    }
    
    var nudgeDuration: Duration {
        get {
            Duration.seconds(settings.nudgeDuration * 60)
        }
    }
    
    var remainingNudge: Duration {
        nudgeDuration - Duration.seconds(elapsed())
    }

    func start(at now: Date = .now) {
        guard state == nil else { return }

        scheduleNudge()
        state = State(startedAt: now)
    }


    func elapsed(at now: Date = .now) -> TimeInterval {
        guard let state else { return 0 }

        let end = state.pausedAt ?? now
        let total = end.timeIntervalSince(state.startedAt) - state.totalPaused

        return max(0, total)
    }
    

    func scheduleNudge() {
        guard settings.isNudgeOn else { return }
        
        let remaining = remainingNudge.timeInterval
        
        guard remaining > 0 else { return }

        Task {
            do {
                try await notifications.scheduleNotificationIn(
                    id: TimerService.nudgeNotificationID,
                    seconds: remaining,
                    title: "Time to wrap up?",
                    body:
                        "You've been for \(nudgeDuration.formatted(.units(allowed: [.minutes], width: .condensedAbbreviated))). Tap Done when you're ready."
                )
            } catch let error as UNError where error.code == .notificationsNotAllowed {
                settings.isNudgeOn = false
            } catch {
                print("Failed to schedule nudge:", error)
            }
        }
    }
    
    func cancelNudge() {
        notifications.cancelPendingNotification(ids: [
            TimerService.nudgeNotificationID
        ])
    }
    

    func pause(at now: Date = .now) {
        guard var current = state, current.pausedAt == nil else { return }
        cancelNudge()

        current.pausedAt = now
        state = current
    }

    func stop(at now: Date = .now) -> Session? {
        pause(at: now)

        guard let state, let endedAt = state.pausedAt else { return nil }

        return Session(
            startedAt: state.startedAt,
            endedAt: endedAt,
            pauseDuration: state.totalPaused,
            draft: true
        )
    }

    func reset() {
        cancelNudge()
        state = nil
    }

    func resume(at now: Date = .now) {
        guard var current = state, let pausedAt = current.pausedAt else {
            return
        }

        scheduleNudge()
        current.totalPaused += now.timeIntervalSince(pausedAt)
        current.pausedAt = nil
        state = current
    }

    private func save() {
        if let state, let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: Self.storageKey)
        } else {
            defaults.removeObject(forKey: Self.storageKey)
        }
    }

    private static func load(from defaults: UserDefaults) -> State? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }

        return try? JSONDecoder().decode(State.self, from: data)
    }
}
