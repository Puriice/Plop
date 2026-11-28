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
    private let defaults: UserDefaults
    private let notifications: NotificationService
    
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
            defaults.set(isTimerOnLockScreen, forKey: SettingKey.isTimerOnLockScreen)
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
    
    init(defaults: UserDefaults = .standard, notifications: NotificationService = NotificationService()) {
        self.defaults = defaults
        self.notifications = notifications
        
        nudgeDuration = defaults.object(forKey: SettingKey.nudgeDuration) as? Int ?? 10
        isTimerOnLockScreen = defaults.bool(forKey: SettingKey.isTimerOnLockScreen)
        isHaptics = defaults.bool(forKey: SettingKey.isHapticOn)
        isFaceIDOn = defaults.bool(forKey: SettingKey.isLockWithFaceID)
        isCloudSyncOn = defaults.bool(forKey: SettingKey.isCloudSync)
        isNudgeOn = defaults.bool(forKey: SettingKey.isNudgeOn)
        isDailyCheckin = defaults.bool(forKey: SettingKey.isDailyCheckinOn)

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
    
    func requestNotification() {
        Task {
            do {
                try await notifications.requestNotificationPermissions()
            } catch NotificationError.permissionReject {
                isNudgeOn = false
            } catch NotificationError.permissionDenied {
                await openNotificationSettings()
                isNudgeOn = await notifications.isAuthorized()
            } catch {
                isNudgeOn = false
            }
            
            return
        }
    }
    
    func setNudgeStatus(isOn: Bool) {
        if isOn {
            requestNotification()
        }
            
        defaults.set(isOn, forKey: SettingKey.isNudgeOn)
    }
    
    func setDailyLoginStatus(isOn: Bool) {
        if isOn {
            requestNotification()
        }
        
        defaults.set(isOn, forKey: SettingKey.isDailyCheckinOn)
    }
    
    @MainActor
    private func openNotificationSettings() async {
        guard let url = URL(string: UIApplication.openNotificationSettingsURLString) else { return }
        await UIApplication.shared.open(url)
    }
}
