//
//  StatsViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 9/12/2569 BE.
//
import Foundation
import SwiftData

@Observable
final class StatsViewModel {
    var today: Date = .now
    var selectingDay: Date

    var weekInterval: DateInterval {
        let end =
            Calendar.current.date(byAdding: .day, value: 1, to: today)
            ?? .distantFuture
        let start =
            Calendar.current.date(byAdding: .day, value: -7, to: today)
            ?? .distantPast

        return DateInterval(start: start, end: end)
    }

    var weekdays: [Date] {
        let dateInterval = weekInterval

        return Array(
            Calendar.current.dates(
                byAdding: .day,
                startingAt: dateInterval.start,
                in: dateInterval.start..<dateInterval.end
            )
        )
    }

    var weekRangeText: String {
        guard let first = weekdays.first, let last = weekdays.last else {
            return ""
        }
        return (first..<last).formatted(.interval.day().month(.abbreviated))
    }

    init(today: Date = Calendar.current.startOfDay(for: .now)) {
        self.today = today
        self.selectingDay = today
    }

    func groupByDay(_ sessions: [Session]) -> [Date: [Session]] {
        Dictionary(grouping: sessions) {
            Calendar.current.startOfDay(for: $0.startedAt)
        }
    }

    func filterBySelectingDay(_ sessions: [Session], on day: Date) -> [Session]
    {
        guard !sessions.isEmpty else { return [] }

        return sessions.filter {
            Calendar.current.isDate($0.startedAt, inSameDayAs: day)
        }
    }

    func totalDuration(_ sessions: [Date: [Session]], on day: Date)
        -> TimeInterval
    {
        guard let filtered = sessions[day] else { return 0 }

        return filtered.reduce(0) { prev, curr in
            prev + curr.duration
        }
    }

    func barRatios(_ sessions: [Date: [Session]]) -> [Date: Double] {
        let total = sessions.mapValues { $0.reduce(0) { $0 + $1.duration } }
        let maxTotal = total.values.max() ?? 0

        guard maxTotal > 0 else { return [:] }

        return total.mapValues { max($0 / maxTotal, 0.05) }
    }

    func averageTime(_ sessions: [Session]) -> Duration {
        guard !sessions.isEmpty else { return Duration.seconds(0) }
        return Duration.seconds(
            sessions.reduce(0.0) { $0 + $1.duration } / Double(sessions.count)
        )
    }

    func longest(_ sessions: [Session]) -> Duration {
        let max = sessions.max { $0.duration < $1.duration }

        return Duration.seconds(max?.duration ?? 0)
    }
    
    func usualTime(_ sessions: [Session]) -> Date? {
        let calendar = Calendar.current
        let minutesPerDay = 24.0 * 60
        
        var x = 0.0, y = 0.0
        for session in sessions {
            let components = calendar.dateComponents([.hour, .minute], from: session.startedAt)
            let minutes = Double((components.hour ?? 0) * 60 + (components.minute ?? 0))
            let angle = minutes / minutesPerDay * 2 * .pi
            x += cos(angle)
            y += sin(angle)
        }
        // No sessions, or times spread evenly around the clock: no usual time
        guard hypot(x, y) > 1e-6 else { return nil }
        
        var angle = atan2(y, x)
        if angle < 0 { angle += 2 * .pi }
        let mean = Int((angle / (2 * .pi) * minutesPerDay).rounded()) % Int(minutesPerDay)
        
        return calendar.date(bySettingHour: mean / 60, minute: mean % 60, second: 0, of: today)
    }
    
    func steadyRoutine(_ sessions: [Session], windowHours: Int = 2) -> DateInterval? {
        // Too few sessions to call it a routine
        guard sessions.count >= 3 else { return nil }
        
        let calendar = Calendar.current
        var hourCounts = Array(repeating: 0, count: 24)
        for session in sessions {
            hourCounts[calendar.component(.hour, from: session.startedAt)] += 1
        }
        
        let windows = (0..<24).map { startHour in
            (startHour, (0..<windowHours).reduce(0) { $0 + hourCounts[(startHour + $1) % 24] })
        }
        guard let best = windows.max(by: { $0.1 < $1.1 }),
              Double(best.1) / Double(sessions.count) > 0.5,
              let start = calendar.date(bySettingHour: best.0, minute: 0, second: 0, of: today)
        else { return nil }
        
        return DateInterval(start: start, duration: TimeInterval(windowHours * 3600))
    }
}
