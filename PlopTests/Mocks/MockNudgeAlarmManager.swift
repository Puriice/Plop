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

    private(set) var scheduledNudges: [TimeInterval] = []
    private(set) var cancelNudgeCount = 0

    func requestAlarmPermissions() async throws {
        if let requestPermissionsError { throw requestPermissionsError }
    }
    func isAuthorized() -> Bool { isAuthorizedResult }

    func scheduleNudge(in seconds: TimeInterval) async throws {
        if let scheduleNudgeError { throw scheduleNudgeError }
        scheduledNudges.append(seconds)
    }

    func cancelNudge() { cancelNudgeCount += 1 }
}
