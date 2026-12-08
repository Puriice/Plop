//
//  SettingServiceTests.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import Foundation
import Testing
import UserNotifications
@testable import Plop

@MainActor
final class SettingServiceTests {
    private let suiteName = "SettingServiceTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let notifications = MockNotificationManager()
    private let alarms = MockNudgeAlarmManager()

    init() {
        defaults = UserDefaults(suiteName: suiteName)!
    }

    deinit {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeSUT(_ values: [String: Any] = [:]) -> SettingService {
        for (key, value) in values {
            defaults.set(value, forKey: key)
        }
        return SettingService(defaults: defaults, notifications: notifications, alarms: alarms)
    }

    /// Lets the `Task`s spawned by the service run.
    private func settle() async {
        for _ in 0..<10 { await Task.yield() }
    }

    private func time(hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now)!
    }

    // MARK: - Init

    @Test func init_withEmptyDefaults_usesDefaultValues() {
        let settings = makeSUT()
        let remindAt = Calendar.current.dateComponents([.hour, .minute], from: settings.remindAt)

        #expect(settings.nudgeDuration == 10)
        #expect(settings.isNudgeOn == false)
        #expect(settings.isTimerOnLockScreen == false)
        #expect(settings.isHaptics == false)
        #expect(settings.isDailyCheckin == false)
        #expect(settings.isFaceIDOn == false)
        #expect(settings.isCloudSyncOn == false)
        #expect(remindAt.hour == 20)
        #expect(remindAt.minute == 0)
    }

    @Test func init_loadsStoredValues() {
        let settings = makeSUT([
            SettingKey.nudgeDuration: 15,
            SettingKey.isNudgeOn: true,
            SettingKey.isTimerOnLockScreen: true,
            SettingKey.isHapticOn: true,
            SettingKey.isDailyCheckinOn: true,
            SettingKey.remindAt: 7 * 60 + 30,
            SettingKey.isLockWithFaceID: true,
            SettingKey.isCloudSync: true,
        ])
        let remindAt = Calendar.current.dateComponents([.hour, .minute], from: settings.remindAt)

        #expect(settings.nudgeDuration == 15)
        #expect(settings.isNudgeOn)
        #expect(settings.isTimerOnLockScreen)
        #expect(settings.isHaptics)
        #expect(settings.isDailyCheckin)
        #expect(settings.isFaceIDOn)
        #expect(settings.isCloudSyncOn)
        #expect(remindAt.hour == 7)
        #expect(remindAt.minute == 30)
    }

    @Test func init_whenNotificationsNotAuthorized_turnsCheckinOffOnly() async {
        notifications.isAuthorizedResult = false
        let settings = makeSUT([
            SettingKey.isNudgeOn: true,
            SettingKey.isDailyCheckinOn: true,
        ])

        await settle()

        #expect(settings.isNudgeOn)
        #expect(settings.isDailyCheckin == false)
        #expect(defaults.bool(forKey: SettingKey.isDailyCheckinOn) == false)
    }

    @Test func init_whenAlarmsNotAuthorized_turnsNudgeOffOnly() async {
        alarms.isAuthorizedResult = false
        let settings = makeSUT([
            SettingKey.isNudgeOn: true,
            SettingKey.isDailyCheckinOn: true,
        ])

        await settle()

        #expect(settings.isNudgeOn == false)
        #expect(settings.isDailyCheckin)
        #expect(defaults.bool(forKey: SettingKey.isNudgeOn) == false)
    }

    @Test func init_whenAuthorized_keepsNotificationSettingsOn() async {
        let settings = makeSUT([
            SettingKey.isNudgeOn: true,
            SettingKey.isDailyCheckinOn: true,
        ])

        await settle()

        #expect(settings.isNudgeOn)
        #expect(settings.isDailyCheckin)
    }

    // MARK: - Persistence

    @Test func simpleSettings_arePersisted() {
        let settings = makeSUT()

        settings.nudgeDuration = 25
        settings.isTimerOnLockScreen = true
        settings.isHaptics = true
        settings.isFaceIDOn = true
        settings.isCloudSyncOn = true

        #expect(defaults.integer(forKey: SettingKey.nudgeDuration) == 25)
        #expect(defaults.bool(forKey: SettingKey.isTimerOnLockScreen))
        #expect(defaults.bool(forKey: SettingKey.isHapticOn))
        #expect(defaults.bool(forKey: SettingKey.isLockWithFaceID))
        #expect(defaults.bool(forKey: SettingKey.isCloudSync))
    }

    @Test func remindAt_isPersistedAsMinutes() {
        let settings = makeSUT()

        settings.remindAt = time(hour: 8, minute: 45)

        #expect(defaults.integer(forKey: SettingKey.remindAt) == 8 * 60 + 45)
    }

    // MARK: - Nudge

    @Test func nudgeOn_whenPermissionGranted_staysOn() async {
        let settings = makeSUT()

        settings.isNudgeOn = true
        await settle()

        #expect(settings.isNudgeOn)
        #expect(defaults.bool(forKey: SettingKey.isNudgeOn))
    }

    @Test func nudgeOn_whenPermissionRejected_turnsOff() async {
        alarms.requestPermissionsError = NotificationError.permissionReject
        let settings = makeSUT()

        settings.isNudgeOn = true
        await settle()

        #expect(settings.isNudgeOn == false)
        #expect(defaults.bool(forKey: SettingKey.isNudgeOn) == false)
    }

    @Test func nudgeOff_isPersisted() async {
        let settings = makeSUT([SettingKey.isNudgeOn: true])

        settings.isNudgeOn = false

        #expect(defaults.bool(forKey: SettingKey.isNudgeOn) == false)
    }

    // MARK: - Daily check-in

    @Test func dailyCheckinOn_whenPermissionGranted_schedulesReminder() async throws {
        let settings = makeSUT()
        settings.remindAt = time(hour: 9, minute: 15)

        settings.isDailyCheckin = true
        await settle()

        let reminder = try #require(notifications.scheduledReminders.first)
        #expect(notifications.scheduledReminders.count == 1)
        #expect(reminder == settings.remindAt)
        #expect(settings.isDailyCheckin)
        #expect(defaults.bool(forKey: SettingKey.isDailyCheckinOn))
    }

    @Test func dailyCheckinOn_whenPermissionRejected_turnsOffAndCancels() async {
        notifications.requestPermissionsError = NotificationError.permissionReject
        let settings = makeSUT()

        settings.isDailyCheckin = true
        await settle()

        #expect(settings.isDailyCheckin == false)
        #expect(defaults.bool(forKey: SettingKey.isDailyCheckinOn) == false)
        #expect(notifications.scheduledReminders.isEmpty)
        #expect(notifications.cancelReminderCount >= 1)
    }

    @Test func dailyCheckinOff_cancelsReminder() {
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])

        settings.isDailyCheckin = false

        #expect(notifications.cancelReminderCount == 1)
        #expect(defaults.bool(forKey: SettingKey.isDailyCheckinOn) == false)
    }

    @Test func remindAt_whenCheckinOn_reschedulesReminder() async throws {
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])
        let newTime = time(hour: 6, minute: 0)

        settings.remindAt = newTime
        await settle()

        let reminder = try #require(notifications.scheduledReminders.last)
        #expect(reminder == newTime)
    }

    @Test func remindAt_whenCheckinOff_doesNotSchedule() async {
        let settings = makeSUT()

        settings.remindAt = time(hour: 6, minute: 0)
        await settle()

        #expect(notifications.scheduledReminders.isEmpty)
    }

    @Test func scheduleReminder_whenNotificationsNotAllowed_turnsCheckinOff() async {
        notifications.scheduleReminderError = UNError(.notificationsNotAllowed)
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])

        settings.scheduleReminder()
        await settle()

        #expect(settings.isDailyCheckin == false)
        #expect(defaults.bool(forKey: SettingKey.isDailyCheckinOn) == false)
    }

    @Test func scheduleReminder_whenOtherError_keepsCheckinOn() async {
        struct Failure: Error {}
        notifications.scheduleReminderError = Failure()
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])

        settings.scheduleReminder()
        await settle()

        #expect(settings.isDailyCheckin)
    }

    @Test func refreshReminder_whenLoggedToday_skipsToday() async throws {
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])

        settings.refreshReminder(hasLoggedToday: true)
        await settle()

        #expect(try #require(notifications.scheduledSkipToday.last))
    }

    @Test func refreshReminder_afterNewDay_restoresToday() async throws {
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])

        settings.refreshReminder(hasLoggedToday: true)
        settings.refreshReminder(hasLoggedToday: false)
        await settle()

        #expect(try #require(notifications.scheduledSkipToday.last) == false)
    }

    @Test func refreshReminder_whenCheckinOff_doesNotSchedule() async {
        let settings = makeSUT()

        settings.refreshReminder(hasLoggedToday: true)
        await settle()

        #expect(notifications.scheduledReminders.isEmpty)
    }

    @Test func remindAt_whenLoggedToday_keepsSkippingToday() async throws {
        let settings = makeSUT([SettingKey.isDailyCheckinOn: true])
        settings.refreshReminder(hasLoggedToday: true)

        settings.remindAt = time(hour: 6, minute: 0)
        await settle()

        #expect(try #require(notifications.scheduledSkipToday.last))
    }

    // MARK: - Refresh

    @Test func refreshNotificationSettings_withoutPendingReturn_changesNothing() async {
        let settings = makeSUT()

        await settings.refreshSettings()

        #expect(settings.isNudgeOn == false)
        #expect(settings.isDailyCheckin == false)
    }
}
