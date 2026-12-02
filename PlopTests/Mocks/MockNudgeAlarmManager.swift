//
//  MockNudgeAlarmManager.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//

import Foundation
@testable import Plop

@MainActor
final class MockNudgeAlarmManager: NudgeAlarmManager {
    var isAuthorizedResult = true
    var requestPermissionsError: Error?
    var scheduleNudgeError: Error?
    var snoozedAt: Date?

    private(set) var scheduledNudges: [(seconds: TimeInterval, snoozeDuration: TimeInterval)] = []
    private(set) var cancelNudgeCount = 0

    func requestAlarmPermissions() async throws {
        if let requestPermissionsError { throw requestPermissionsError }
    }
    func isAuthorized() -> Bool { isAuthorizedResult }

    func scheduleNudge(in seconds: TimeInterval, snoozeDuration: TimeInterval) async throws {
        if let scheduleNudgeError { throw scheduleNudgeError }
        scheduledNudges.append((seconds, snoozeDuration))
    }

    func cancelNudge() { cancelNudgeCount += 1 }

    func takeSnoozedAt() -> Date? {
        defer { snoozedAt = nil }
        return snoozedAt
    }
}
