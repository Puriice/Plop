//
//  SettingService.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 25/11/2569 BE.
//
import Foundation
import SwiftData
import UIKit

@Observable
final class SettingService {
    private static let remindAtNotificationID = "notification.remindAt"
    
    private enum RequestSource {
        case nudge, checkin
    }

    private let defaults: UserDefaults
    private let notifications: NotificationService

    private var pendingSettingsReturn: (nudge: Bool, checkin: Bool) = (false, false)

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
            defaults.set(isFaceIDOn, forKey: SettingKey.isLockWithFaceID)
        }
    }

    var isCloudSyncOn: Bool {
        didSet {
            defaults.set(isCloudSyncOn, forKey: SettingKey.isCloudSync)
        }
    }

    init(
        defaults: UserDefaults = .standard,
        notifications: NotificationService = NotificationService()
    ) {
        self.defaults = defaults
        self.notifications = notifications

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
            guard await !notifications.isAuthorized() else { return }

            if isNudgeOn {
                isNudgeOn = false
                defaults.set(false, forKey: SettingKey.isNudgeOn)
            }

            if isDailyCheckin {
                isDailyCheckin = false
                defaults.set(false, forKey: SettingKey.isDailyCheckinOn)
            }
        }
    }

    func refreshNotificationSettings() async {
        guard pendingSettingsReturn.nudge || pendingSettingsReturn.checkin else { return }
        
        defer {
            pendingSettingsReturn = (false, false)
        }
        
        guard await notifications.isAuthorized() else { return }
        if pendingSettingsReturn.nudge { isNudgeOn = true }
        if pendingSettingsReturn.checkin { isDailyCheckin = true }
    }

    private func requestNotification(from: RequestSource) async -> Bool {
        do {
            try await notifications.requestNotificationPermissions()
            return true
        } catch NotificationError.permissionReject {
            return false
        } catch NotificationError.permissionDenied {
            switch from {
            case .nudge:
                pendingSettingsReturn.nudge = true
            case .checkin:
                pendingSettingsReturn.checkin = true
            }
            
            await openNotificationSettings()
            return await notifications.isAuthorized()
        } catch {
            return false
        }
    }

    func setNudgeStatus(isOn: Bool) {
        defaults.set(isOn, forKey: SettingKey.isNudgeOn)

        guard isOn else { return }

        Task {
            let isOn = await requestNotification(from: .nudge)

            guard !isOn else { return }

            self.isNudgeOn = false
        }
    }

    func scheduleReminder() {
        Task {
            do {
                try await notifications.scheduleNotificationAt(
                    id: SettingService.remindAtNotificationID,
                    date: remindAt,
                    repeats: true,
                    title: "Quick check-in",
                    body: "Nothing recorded today. That's fine, just checking."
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
        notifications.cancelPendingNotification(ids: [
            SettingService.remindAtNotificationID
        ])
    }

    func setDailyLoginStatus(isOn: Bool) {
        defaults.set(isOn, forKey: SettingKey.isDailyCheckinOn)

        guard isOn else {
            cancelReminder()
            return
        }

        Task {
            let grant = await requestNotification(from: .checkin)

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
    private func openNotificationSettings() async {
        guard
            let url = URL(
                string: UIApplication.openNotificationSettingsURLString
            )
        else { return }
        await UIApplication.shared.open(url)
    }
}
