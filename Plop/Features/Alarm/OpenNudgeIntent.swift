//
//  OpenNudgeIntent.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//


import AlarmKit
import AppIntents

struct OpenNudgeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Open Plop"
    static var supportedModes: IntentModes = .foreground  // opens the app

    @Parameter(title: "Alarm ID")
    var alarmID: String

    init(alarmID: String) { self.alarmID = alarmID }
    init() {}

    func perform() throws -> some IntentResult {
        if let id = UUID(uuidString: alarmID) {
            try AlarmManager.shared.stop(id: id)
        }
        return .result()
    }
}