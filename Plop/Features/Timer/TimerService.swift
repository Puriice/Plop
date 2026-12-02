//
//  Timer.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 23/11/2569 BE.
//

import Foundation
import SwiftData

@Observable
final class TimerService {
    private struct State: Codable {
        var startedAt: Date
        var pausedAt: Date?
        var totalPaused: TimeInterval = 0
        var nudgeAt: TimeInterval?
    }

    private var state: State? {
        didSet { save() }
    }

    private let defaults: UserDefaults
    private let settings: SettingService
    private let alarms: NudgeAlarmManager
    private static let storageKey = "timer.state"

    init(
        defaults: UserDefaults = .standard,
        settings: SettingService = SettingService(),
        alarms: NudgeAlarmManager = NudgeAlarmService()
    ) {
        self.defaults = defaults
        self.settings = settings
        self.state = Self.load(from: defaults)
        self.alarms = alarms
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
        Duration.seconds(settings.nudgeDuration * 60)
    }

    var nudgeAt: Duration {
        state?.nudgeAt.map { Duration.seconds($0) } ?? nudgeDuration
    }

    var remainingNudge: Duration {
        nudgeAt - Duration.seconds(elapsed())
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

        guard alarms.isAuthorized() else {
            settings.isNudgeOn = false
            return
        }

        Task {
            do {
                try await alarms.scheduleNudge(
                    in: remaining,
                    snoozeDuration: nudgeDuration.timeInterval
                )
            } catch {
                print("Failed to schedule nudge:", error)
            }
        }
    }

    func cancelNudge() {
        alarms.cancelNudge()
    }

    /// Moves the nudge to one `nudgeDuration` after the user snoozed.
    func applySnooze() {
        guard state != nil, let snoozedAt = alarms.takeSnoozedAt() else {
            return
        }

        let snoozedNudgeAt = elapsed(at: snoozedAt) + nudgeDuration.timeInterval
        state?.nudgeAt = snoozedNudgeAt
    }

    func pause(at now: Date = .now) {
        applySnooze()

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
