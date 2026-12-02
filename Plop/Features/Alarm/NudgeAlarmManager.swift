//
//  NudgeAlarmManager.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//
import Foundation

protocol NudgeAlarmManager {
    func requestAlarmPermissions() async throws
    func isAuthorized() -> Bool

    func scheduleNudge(
        in seconds: TimeInterval,
        snoozeDuration: TimeInterval
    ) async throws
    func cancelNudge()

    /// Returns when the user last snoozed the nudge, then clears it.
    func takeSnoozedAt() -> Date?
}
