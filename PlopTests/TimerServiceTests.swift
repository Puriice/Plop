//
//  TimerServiceTests.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import Foundation
import Testing
@testable import Plop

@MainActor
final class TimerServiceTests {
    private let suiteName = "TimerServiceTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let notifications = MockNotificationManager()
    private let alarms = MockNudgeAlarmManager()
    private let t0 = Date(timeIntervalSinceReferenceDate: 0)

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeSUT(isNudgeOn: Bool = false, nudgeDuration: Int = 10) -> (TimerService, SettingService) {
        defaults.set(isNudgeOn, forKey: SettingKey.isNudgeOn)
        defaults.set(nudgeDuration, forKey: SettingKey.nudgeDuration)

        let settings = SettingService(defaults: defaults, notifications: notifications, alarms: alarms)
        let timer = TimerService(defaults: defaults, settings: settings, alarms: alarms)
        return (timer, settings)
    }

    /// Lets the `Task`s spawned by `scheduleNudge()` run.
    private func settle() async {
        for _ in 0..<10 { await Task.yield() }
    }

    // MARK: - Lifecycle

    @Test func initialState_isNotRunning() {
        let (timer, _) = makeSUT()

        #expect(timer.isRunning == false)
        #expect(timer.isPaused == false)
        #expect(timer.startedAt == nil)
        #expect(timer.elapsed(at: t0) == 0)
    }

    @Test func start_beginsRunning() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)

        #expect(timer.isRunning)
        #expect(timer.isPaused == false)
        #expect(timer.startedAt == t0)
        #expect(timer.elapsed(at: t0 + 90) == 90)
    }

    @Test func start_whenAlreadyRunning_isIgnored() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.start(at: t0 + 50)

        #expect(timer.startedAt == t0)
    }

    @Test func elapsed_neverNegative() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)

        #expect(timer.elapsed(at: t0 - 10) == 0)
    }

    @Test func pause_freezesElapsed() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.pause(at: t0 + 60)

        #expect(timer.isPaused)
        #expect(timer.elapsed(at: t0 + 500) == 60)
    }

    @Test func resume_excludesPausedTime() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.pause(at: t0 + 60)
        timer.resume(at: t0 + 100)

        #expect(timer.isPaused == false)
        #expect(timer.elapsed(at: t0 + 160) == 120)
    }

    @Test func resume_whenNotPaused_isIgnored() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.resume(at: t0 + 100)

        #expect(timer.elapsed(at: t0 + 100) == 100)
    }

    @Test func reset_clearsState() {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.reset()

        #expect(timer.isRunning == false)
        #expect(timer.startedAt == nil)
    }

    // MARK: - Stop

    @Test func stop_returnsDraftSession() throws {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.pause(at: t0 + 60)
        timer.resume(at: t0 + 100)
        let session = try #require(timer.stop(at: t0 + 160))

        #expect(session.startedAt == t0)
        #expect(session.endedAt == t0 + 160)
        #expect(session.pauseDuration == 40)
        #expect(session.duration == 120)
        #expect(session.draft)
    }

    @Test func stop_whilePaused_endsAtPauseTime() throws {
        let (timer, _) = makeSUT()

        timer.start(at: t0)
        timer.pause(at: t0 + 60)
        let session = try #require(timer.stop(at: t0 + 300))

        #expect(session.endedAt == t0 + 60)
    }

    @Test func stop_whenNotRunning_returnsNil() {
        let (timer, _) = makeSUT()

        #expect(timer.stop(at: t0) == nil)
    }

    // MARK: - Persistence

    @Test func state_isRestoredFromDefaults() {
        let (timer, settings) = makeSUT()
        timer.start(at: t0)
        timer.pause(at: t0 + 30)

        let restored = TimerService(defaults: defaults, settings: settings, alarms: alarms)

        #expect(restored.isRunning)
        #expect(restored.isPaused)
        #expect(restored.startedAt == t0)
        #expect(restored.elapsed(at: t0 + 999) == 30)
    }

    @Test func reset_removesPersistedState() {
        let (timer, settings) = makeSUT()
        timer.start(at: t0)
        timer.reset()

        let restored = TimerService(defaults: defaults, settings: settings, alarms: alarms)

        #expect(restored.isRunning == false)
        #expect(defaults.data(forKey: "timer.state") == nil)
    }

    // MARK: - Nudge

    @Test func nudgeDuration_comesFromSettingsInMinutes() {
        let (timer, _) = makeSUT(nudgeDuration: 15)

        #expect(timer.nudgeDuration == .seconds(900))
    }

    @Test func start_withNudgeOn_schedulesFullNudge() async throws {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        await settle()

        let nudge = try #require(alarms.scheduledNudges.first)
        #expect(alarms.scheduledNudges.count == 1)
        #expect(nudge.seconds == 600)
        #expect(nudge.snoozeDuration == 600)
    }

    @Test func start_withNudgeOff_doesNotSchedule() async {
        let (timer, _) = makeSUT(isNudgeOn: false)

        timer.start(at: t0)
        await settle()

        #expect(alarms.scheduledNudges.isEmpty)
    }

    @Test func pause_cancelsNudge() {
        let (timer, _) = makeSUT(isNudgeOn: true)

        timer.start(at: t0)
        timer.pause(at: t0 + 60)

        #expect(alarms.cancelNudgeCount == 1)
    }

    @Test func resume_schedulesRemainingNudge() async throws {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        timer.pause(at: t0 + 120)
        timer.resume(at: t0 + 200)
        await settle()

        #expect(alarms.scheduledNudges.count == 2)
        let nudge = try #require(alarms.scheduledNudges.last)
        #expect(nudge.seconds == 480)
    }

    @Test func reset_cancelsNudge() {
        let (timer, _) = makeSUT(isNudgeOn: true)

        timer.start(at: t0)
        timer.reset()

        #expect(alarms.cancelNudgeCount == 1)
    }

    // MARK: - Snooze

    @Test func applySnooze_movesNudgeOneNudgeDurationAfterSnooze() {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        alarms.snoozedAt = t0 + 600
        timer.applySnooze()

        #expect(timer.nudgeAt == .seconds(1200))
        #expect(alarms.snoozedAt == nil)
    }

    @Test func applySnooze_withoutSnooze_keepsNudgeDuration() {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        timer.applySnooze()

        #expect(timer.nudgeAt == .seconds(600))
    }

    @Test func applySnooze_whenNotRunning_isIgnored() {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        alarms.snoozedAt = t0
        timer.applySnooze()

        #expect(timer.isRunning == false)
        #expect(timer.nudgeAt == .seconds(600))
    }

    @Test func applySnooze_excludesPausedTime() {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        timer.pause(at: t0 + 60)
        timer.resume(at: t0 + 160)
        alarms.snoozedAt = t0 + 700
        timer.applySnooze()

        #expect(timer.nudgeAt == .seconds(1200))
    }

    @Test func resume_afterSnooze_schedulesRemainingSnooze() async throws {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        alarms.snoozedAt = t0 + 600
        timer.pause(at: t0 + 900)
        timer.resume(at: t0 + 1000)
        await settle()

        let nudge = try #require(alarms.scheduledNudges.last)
        #expect(nudge.seconds == 300)
    }

    @Test func snoozedNudgeAt_isRestoredFromDefaults() {
        let (timer, settings) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        alarms.snoozedAt = t0 + 600
        timer.applySnooze()

        let restored = TimerService(defaults: defaults, settings: settings, alarms: alarms)

        #expect(restored.nudgeAt == .seconds(1200))
    }

    @Test func scheduleNudge_whenAlarmsNotAllowed_turnsNudgeOff() async {
        let (timer, settings) = makeSUT(isNudgeOn: true)
        alarms.isAuthorizedResult = false

        timer.start(at: t0)
        await settle()

        #expect(alarms.scheduledNudges.isEmpty)

        #expect(settings.isNudgeOn == false)
        #expect(defaults.bool(forKey: SettingKey.isNudgeOn) == false)
    }

    @Test func scheduleNudge_whenOtherError_keepsNudgeOn() async {
        struct Failure: Error {}
        let (timer, settings) = makeSUT(isNudgeOn: true)
        alarms.scheduleNudgeError = Failure()

        timer.start(at: t0)
        await settle()

        #expect(settings.isNudgeOn)
    }
}
