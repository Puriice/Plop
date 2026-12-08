//
//  SettingService.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 25/11/2569 BE.
//
import Foundation
import LocalAuthentication
import SwiftData
import UIKit

@Observable
final class SettingService {
    private let defaults: UserDefaults
    private let notifications: NotificationManager
    private let alarms: NudgeAlarmManager

    private var pendingSettingsReturn:
        (nudge: Bool, checkin: Bool, faceID: Bool) = (
            false, false, false
        )

    var isNudgeOn: Bool {
        didSet {
            setNudgeStatus(isOn: isNudgeOn)
        }
    }

    var nudgeDuration: Int {
        didSet {
            defaults.set(nudgeDuration, forKey: SettingKey.nudgeDuration)
        }
    }

    var isTimerOnLockScreen: Bool {
        didSet {
            defaults.set(
                isTimerOnLockScreen,
                forKey: SettingKey.isTimerOnLockScreen
            )
        }
    }

    var isHaptics: Bool {
        didSet {
            defaults.set(isHaptics, forKey: SettingKey.isHapticOn)
        }
    }

    var isDailyCheckin: Bool {
        didSet {
            setDailyLoginStatus(isOn: isDailyCheckin)
        }
    }

    var remindAt: Date {
        didSet {
            setRemindAt(remindAt)
        }
    }

    var isFaceIDOn: Bool {
        didSet {
            setFaceID(isOn: isFaceIDOn)
        }
    }

    var isCloudSyncOn: Bool {
        didSet {
            defaults.set(isCloudSyncOn, forKey: SettingKey.isCloudSync)
        }
    }

    private(set) var faceIDIssue: FaceIDIssue?

    private var hasLoggedToday = false

    init(
        defaults: UserDefaults = .standard,
        notifications: NotificationManager = NotificationService(),
        alarms: NudgeAlarmManager = NudgeAlarmService()
    ) {
        self.defaults = defaults
        self.notifications = notifications
        self.alarms = alarms

        nudgeDuration =
            defaults.object(forKey: SettingKey.nudgeDuration) as? Int ?? 10
        isTimerOnLockScreen = defaults.bool(
            forKey: SettingKey.isTimerOnLockScreen
        )
        isHaptics = defaults.bool(forKey: SettingKey.isHapticOn)
        isFaceIDOn = defaults.bool(forKey: SettingKey.isLockWithFaceID)
        isCloudSyncOn = defaults.bool(forKey: SettingKey.isCloudSync)

        isNudgeOn = defaults.bool(forKey: SettingKey.isNudgeOn)
        isDailyCheckin = defaults.bool(forKey: SettingKey.isDailyCheckinOn)

        let minutes =
            defaults.object(forKey: SettingKey.remindAt) as? Int ?? 20 * 60
        remindAt =
            Calendar.current.date(
                bySettingHour: minutes / 60,
                minute: minutes % 60,
                second: 0,
                of: .now
            ) ?? .now

        Task {
            if isNudgeOn, !alarms.isAuthorized() {
                isNudgeOn = false
                defaults.set(false, forKey: SettingKey.isNudgeOn)
            }

            guard await !notifications.isAuthorized() else { return }

            if isDailyCheckin {
                isDailyCheckin = false
                defaults.set(false, forKey: SettingKey.isDailyCheckinOn)
            }
        }
    }

    func refreshSettings() async {
        defer {
            pendingSettingsReturn = (false, false, false)
        }

        refreshFaceIDSettings()

        await refreshNotificationSettings()
    }

    func refreshNotificationSettings() async {
        guard pendingSettingsReturn.nudge || pendingSettingsReturn.checkin
        else { return }

        if pendingSettingsReturn.nudge, alarms.isAuthorized() {
            isNudgeOn = true
        }

        if pendingSettingsReturn.checkin, await notifications.isAuthorized() {
            isDailyCheckin = true
        }
    }

    func refreshFaceIDSettings() {
        guard pendingSettingsReturn.faceID else { return }

        let context = LAContext()
        if context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: nil
        ) {
            isFaceIDOn = true
        }
    }

    private func requestNotification() async -> Bool {
        do {
            try await notifications.requestNotificationPermissions()
            return true
        } catch NotificationError.permissionReject {
            return false
        } catch NotificationError.permissionDenied {
            pendingSettingsReturn.checkin = true

            await openSettings(UIApplication.openNotificationSettingsURLString)
            return await notifications.isAuthorized()
        } catch {
            return false
        }
    }

    private func requestAlarm() async -> Bool {
        do {
            try await alarms.requestAlarmPermissions()
            return true
        } catch NotificationError.permissionReject {
            return false
        } catch NotificationError.permissionDenied {
            pendingSettingsReturn.nudge = true

            await openSettings(UIApplication.openSettingsURLString)
            return alarms.isAuthorized()
        } catch {
            return false
        }
    }

    func setNudgeStatus(isOn: Bool) {
        defaults.set(isOn, forKey: SettingKey.isNudgeOn)

        guard isOn else { return }

        Task {
            let isOn = await requestAlarm()

            guard !isOn else { return }

            self.isNudgeOn = false
        }
    }

    func scheduleReminder() {
        Task {
            do {
                try await notifications.scheduleReminder(
                    remindAt: remindAt,
                    skipToday: hasLoggedToday
                )
            } catch let error as UNError
                where error.code == .notificationsNotAllowed
            {
                isDailyCheckin = false
            } catch {
                print("Failed to schedule a reminder:", error)
            }
        }
    }

    func cancelReminder() {
        notifications.cancelReminder()
    }

    /// Skips today's reminder once a session is logged, and brings it back on later days.
    func refreshReminder(hasLoggedToday: Bool) {
        self.hasLoggedToday = hasLoggedToday

        guard isDailyCheckin else { return }
        scheduleReminder()
    }

    func setDailyLoginStatus(isOn: Bool) {
        defaults.set(isOn, forKey: SettingKey.isDailyCheckinOn)

        guard isOn else {
            cancelReminder()
            return
        }

        Task {
            let grant = await requestNotification()

            if grant {
                guard isDailyCheckin else { return }
                scheduleReminder()
            } else {
                cancelReminder()
                isDailyCheckin = false
            }
        }
    }

    func setRemindAt(_ remindAt: Date) {
        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: remindAt
        )
        let minutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)

        defaults.set(minutes, forKey: SettingKey.remindAt)

        guard isDailyCheckin else { return }
        scheduleReminder()
    }

    @MainActor
    private func openSettings(_ urlString: String) async {
        guard let url = URL(string: urlString) else { return }
        await UIApplication.shared.open(url)
    }

    private func setFaceID(isOn: Bool) {
        defaults.set(isFaceIDOn, forKey: SettingKey.isLockWithFaceID)

        guard isOn else { return }

        let context = LAContext()
        var error: NSError?

        guard
            context.canEvaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                error: &error
            )
        else {
            isFaceIDOn = false

            switch (error as? LAError)?.code {
            case .biometryNotEnrolled:
                faceIDIssue = .notEnroll
            case .passcodeNotSet:
                faceIDIssue = .noPasscode
            case .biometryNotAvailable where context.biometryType != .none:
                Task {
                    await openFaceIDSettings()
                }
            default:
                faceIDIssue = .notSupport
            }

            return
        }
        
        guard !defaults.bool(forKey: SettingKey.hasRequestedFaceID) else { return }

        Task { @MainActor in
            defer {
                defaults.set(true, forKey: SettingKey.hasRequestedFaceID)
            }
            do {
                _ = try await context.evaluatePolicy(
                    .deviceOwnerAuthenticationWithBiometrics,
                    localizedReason: "Enable Face ID lock for Plop"
                )
            } catch let error as LAError
                where error.code == .biometryNotAvailable
            {
                isFaceIDOn = false
                faceIDIssue = .denied
            } catch {
                isFaceIDOn = false
            }
        }
    }

    @MainActor
    func openFaceIDSettings() async {
        pendingSettingsReturn.faceID = true
        
        guard
            let url = URL(
                string: UIApplication.openSettingsURLString
            )
        else { return }
        await UIApplication.shared.open(url)
    }
    
    func dismissFaceIDIssue() {
        faceIDIssue = nil
    }
}
