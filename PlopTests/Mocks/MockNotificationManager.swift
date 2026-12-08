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
    var scheduleReminderError: Error?

    private(set) var scheduledReminders: [Date] = []
    private(set) var scheduledSkipToday: [Bool] = []
    private(set) var cancelReminderCount = 0

    func requestNotificationPermissions() async throws {
        if let requestPermissionsError { throw requestPermissionsError }
    }
    func isAuthorized() async -> Bool { isAuthorizedResult }

    func scheduleReminder(remindAt: Date, skipToday: Bool) async throws {
        if let scheduleReminderError { throw scheduleReminderError }
        scheduledReminders.append(remindAt)
        scheduledSkipToday.append(skipToday)
    }

    func cancelReminder() { cancelReminderCount += 1 }
}
