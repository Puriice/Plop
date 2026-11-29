//
//  MockNotificationManager.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import Foundation
@testable import Plop

@MainActor
final class MockNotificationManager: NotificationManager {
    var isAuthorizedResult = true
    var requestPermissionsError: Error?
    var scheduleNudgeError: Error?
    var scheduleReminderError: Error?

    private(set) var scheduledNudges: [(seconds: TimeInterval, nudgeDuration: Duration)] = []
    private(set) var cancelNudgeCount = 0
    private(set) var scheduledReminders: [Date] = []
    private(set) var cancelReminderCount = 0

    func requestNotificationPermissions() async throws {
        if let requestPermissionsError { throw requestPermissionsError }
    }
    func isAuthorized() async -> Bool { isAuthorizedResult }

    func scheduleNudge(in seconds: TimeInterval, nudgeDuration: Duration) async throws {
        if let scheduleNudgeError { throw scheduleNudgeError }
        scheduledNudges.append((seconds, nudgeDuration))
    }

    func cancelNudge() { cancelNudgeCount += 1 }

    func scheduleReminder(remindAt: Date) async throws {
        if let scheduleReminderError { throw scheduleReminderError }
        scheduledReminders.append(remindAt)
    }

    func cancelReminder() { cancelReminderCount += 1 }
}
