//
//  SnoozeNudgeIntent.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//

import AlarmKit
import AppIntents

struct SnoozeNudgeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Snooze"

    @Parameter(title: "Alarm ID")
    var alarmID: String

    init(alarmID: String) { self.alarmID = alarmID }
    init() {}

    /// Records when the user snoozed so the timer can move its nudge,
    /// then starts the alarm's snooze countdown.
    func perform() throws -> some IntentResult {
        guard let id = UUID(uuidString: alarmID) else { return .result() }

        UserDefaults.standard.set(
            Date.now,
            forKey: NudgeAlarmService.snoozedAtKey
        )
        try AlarmManager.shared.countdown(id: id)
        return .result()
    }
}
