//
//  SettingViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 25/11/2569 BE.
//

import Foundation
import SwiftData

@Observable
final class SettingViewModel {
    private let service: SettingService
    
    var isNudgeOn: Bool {
        get {
            service.isNudgeOn
        }
        set {
            service.isNudgeOn = newValue
        }
    }
    
    var nudgeDuration: Int {
        get {
            service.nudgeDuration
        }
        set {
            service.nudgeDuration = min(NudgeDuration.maximum, max(NudgeDuration.minimum, newValue))
        }
    }
    
    var isTimerOnLockScreen: Bool {
        get {
            service.isTimerOnLockScreen
        }
        set {
            service.isTimerOnLockScreen = newValue
        }
    }
    
    var isHaptics: Bool {
        get {
            service.isHaptics
        }
        set {
            service.isHaptics = newValue
        }
    }
    
    var isDailyCheckin: Bool {
        get {
            service.isDailyCheckin
        }
        set {
            service.isDailyCheckin = newValue
        }
    }
    
    var remindAt: Date {
        get {
            service.remindAt
        }
        set {
            service.remindAt = newValue
        }
    }
    
    var isFaceIDOn: Bool {
        get {
            service.isFaceIDOn
        }
        set {
            service.isFaceIDOn = newValue
        }
    }
    
    var isCloudSyncOn: Bool {
        get {
            service.isCloudSyncOn
        }
        set {
            service.isCloudSyncOn = newValue
        }
    }
    
    var faceIDIssue: FaceIDIssue? {
        service.faceIDIssue
    }
    
    var isShowingFaceIDIssue: Bool {
        get { service.faceIDIssue != nil }
        set { if !newValue { service.dismissFaceIDIssue() } }
    }

    init(service: SettingService) {
        self.service = service
    }
    
    func refreshNotificationSettings() async {
        await service.refreshSettings()
    }
    
    func openFaceIDSettings() async {
        await service.openFaceIDSettings()
    }
}
