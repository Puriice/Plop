//
//  FeedbackViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 24/11/2569 BE.
//

import Foundation
import SwiftData

@Observable
final class FeedbackViewModel {
    
    private var session: Session
    private var feel: Feel
    private var type: Bristol
    
    
    var draft: Bool {
        session.draft 
    }
    
    var duration: String {
        Duration.seconds(calculateDuration()).formatted(.units(
            allowed: [.hours, .minutes, .seconds],
            width: .narrow
        ))
    }
    
    var startedAt: Date {
        didSet { pauseDuration = min(pauseDuration, maxPauseDuration) }
    }
    var endedAt: Date {
        didSet { pauseDuration = min(pauseDuration, maxPauseDuration) }
    }
    var pauseDuration: TimeInterval

    var maxPauseDuration: TimeInterval {
        max(0, endedAt.timeIntervalSince(startedAt))
    }

    var timeline: String {
        "\(formatDate(startedAt)) to \(formatDate(endedAt))"
    }
    
    var bristolType: String {
        type.Description()
    }
    
    var note: String
    
    init(session initial: Session?, initDate: Date = .now) {
        let session = initial ?? Session(startedAt: initDate, endedAt: initDate.addingTimeInterval(10), draft: true)
        
        self.session = session
        self.feel = session.feel
        self.type = session.bristolType
        self.note = session.note
        self.startedAt = session.startedAt
        self.endedAt = session.endedAt
        self.pauseDuration = session.pauseDuration
    }
    
    func calculateDuration() -> TimeInterval {
        let total = endedAt.timeIntervalSince(startedAt) - pauseDuration
        
        return max(0, total)
    }

    var endsNextDay: Bool {
        !Calendar.current.isDate(endedAt, inSameDayAs: startedAt)
    }

    /// Keeps the start on its own day and moves the end with it, preserving the session length.
    func setStartTime(_ secondsOfDay: TimeInterval) {
        let length = endedAt.timeIntervalSince(startedAt)
        let start = startedAt.settingSecondsOfDay(secondsOfDay)
        // End first, so the pause clamp in didSet never sees a shorter session.
        endedAt = start.addingTimeInterval(length)
        startedAt = start
    }

    /// The end as seconds from the start of `startedAt`'s day, so times after midnight continue past 24:00.
    var endSecondsOfDay: TimeInterval {
        get { startedAt.secondsOfDay + endedAt.timeIntervalSince(startedAt) }
        set { endedAt = startedAt.addingTimeInterval(newValue - startedAt.secondsOfDay) }
    }

    /// From `startedAt` up to one second before the same time on the next day.
    var endSecondsRange: ClosedRange<TimeInterval> {
        let start = startedAt.secondsOfDay
        return start...(start + 24 * 3600 - 1)
    }

    func formatDate(_ date: Date) -> String {
        return date.formatted(.dateTime.hour().minute())
    }
    
    func isSelect(_ feel: Feel) -> Bool {
        return feel == self.feel
    }
    
    func setFeel(_ feel: Feel) {
        self.feel = feel
    }

    func isSelect(_ type: Bristol) -> Bool {
        return type == self.type
    }
    
    func setType(_ type: Bristol) {
        self.type = type
    }
    
    func save() {
        session.bristolType = type
        session.feel = feel
        session.note = note
        session.startedAt = startedAt
        session.endedAt = endedAt
        session.pauseDuration = pauseDuration
    }
    
    func insert(context: ModelContext) {
        guard session.draft else { return }
        
        session.draft = false
        context.insert(session)
    }
}
