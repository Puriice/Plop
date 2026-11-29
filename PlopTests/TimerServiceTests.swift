//
//  TimerServiceTests.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import Foundation
import Testing
import UserNotifications
@testable import Plop

@MainActor
final class MockNotificationManager: NotificationManager {
    var isAuthorizedResult = true
    var scheduleNudgeError: Error?

    private(set) var scheduledNudges: [(seconds: TimeInterval, nudgeDuration: Duration)] = []
    private(set) var cancelNudgeCount = 0

    func requestNotificationPermissions() async throws {}
    func isAuthorized() async -> Bool { isAuthorizedResult }

    func scheduleNudge(in seconds: TimeInterval, nudgeDuration: Duration) async throws {
        if let scheduleNudgeError { throw scheduleNudgeError }
        scheduledNudges.append((seconds, nudgeDuration))
    }

    func cancelNudge() { cancelNudgeCount += 1 }

    func scheduleReminder(remindAt: Date) async throws {}
    func cancelReminder() {}
}

@MainActor
final class TimerServiceTests {
    private let suiteName = "TimerServiceTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let notifications = MockNotificationManager()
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

        let settings = SettingService(defaults: defaults, notifications: notifications)
        let timer = TimerService(defaults: defaults, settings: settings, notifications: notifications)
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

        let restored = TimerService(defaults: defaults, settings: settings, notifications: notifications)

        #expect(restored.isRunning)
        #expect(restored.isPaused)
        #expect(restored.startedAt == t0)
        #expect(restored.elapsed(at: t0 + 999) == 30)
    }

    @Test func reset_removesPersistedState() {
        let (timer, settings) = makeSUT()
        timer.start(at: t0)
        timer.reset()

        let restored = TimerService(defaults: defaults, settings: settings, notifications: notifications)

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

        let nudge = try #require(notifications.scheduledNudges.first)
        #expect(notifications.scheduledNudges.count == 1)
        #expect(nudge.seconds == 600)
        #expect(nudge.nudgeDuration == .seconds(600))
    }

    @Test func start_withNudgeOff_doesNotSchedule() async {
        let (timer, _) = makeSUT(isNudgeOn: false)

        timer.start(at: t0)
        await settle()

        #expect(notifications.scheduledNudges.isEmpty)
    }

    @Test func pause_cancelsNudge() {
        let (timer, _) = makeSUT(isNudgeOn: true)

        timer.start(at: t0)
        timer.pause(at: t0 + 60)

        #expect(notifications.cancelNudgeCount == 1)
    }

    @Test func resume_schedulesRemainingNudge() async throws {
        let (timer, _) = makeSUT(isNudgeOn: true, nudgeDuration: 10)

        timer.start(at: t0)
        timer.pause(at: t0 + 120)
        timer.resume(at: t0 + 200)
        await settle()

        #expect(notifications.scheduledNudges.count == 2)
        let nudge = try #require(notifications.scheduledNudges.last)
        #expect(nudge.seconds == 480)
    }

    @Test func reset_cancelsNudge() {
        let (timer, _) = makeSUT(isNudgeOn: true)

        timer.start(at: t0)
        timer.reset()

        #expect(notifications.cancelNudgeCount == 1)
    }

    @Test func scheduleNudge_whenNotificationsNotAllowed_turnsNudgeOff() async {
        let (timer, settings) = makeSUT(isNudgeOn: true)
        notifications.scheduleNudgeError = UNError(.notificationsNotAllowed)

        timer.start(at: t0)
        await settle()

        #expect(settings.isNudgeOn == false)
        #expect(defaults.bool(forKey: SettingKey.isNudgeOn) == false)
    }

    @Test func scheduleNudge_whenOtherError_keepsNudgeOn() async {
        struct Failure: Error {}
        let (timer, settings) = makeSUT(isNudgeOn: true)
        notifications.scheduleNudgeError = Failure()

        timer.start(at: t0)
        await settle()

        #expect(settings.isNudgeOn)
    }
}
