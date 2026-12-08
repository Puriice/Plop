//
//  CalendarViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 26/11/2569 BE.
//

import Foundation
import SwiftData

@Observable
final class CalendarViewModel {
    private(set) var monthIndex: Int = 0 
    
    var filteredBy: Options = .Week
    var selectedDate: Date = .now

    var currentMonth: Date {
        return Calendar.current.date(
            byAdding: .month,
            value: monthIndex,
            to: Date.now
        ) ?? Date.now
    }

    var monthTitle: String {
        return currentMonth.formatted(
            Date.VerbatimFormatStyle(
                format: "\(month: .wide) \(year: .defaultDigits)",
                locale: .current,
                timeZone: .current,
                calendar: .current
            )
        )
    }

    var monthInterval: DateInterval? {
        return Calendar.current.dateInterval(of: .month, for: currentMonth)
    }

    var weekdaySymbols: [String] {
        let symbols = Calendar.current.shortWeekdaySymbols
        let shift = Calendar.current.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift])
    }

    var days: [Date] {
        guard let monthInterval else { return [] }

        return [monthInterval.start]
            + Array(
                Calendar.current.dates(
                    byAdding: .day,
                    startingAt: monthInterval.start,
                    in: monthInterval.start..<monthInterval.end
                )
            )
    }

    var padding: Int {
        guard let month = monthInterval else { return 0 }

        let weekday = Calendar.current.component(.weekday, from: month.start)

        return (weekday - Calendar.current.firstWeekday + 7) % 7
    }
    
    func next() {
        guard monthIndex < 0 else { return }
        
        monthIndex += 1
        
        let targetDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedDate)
        
        guard let targetDate else { return }
        
        guard targetDate < Calendar.current.startOfDay(for: .now) else {
            selectedDate = .now
            return
        }
        
        selectedDate = targetDate
    }
    
    func previous() {
        monthIndex -= 1
        
        let targetDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedDate)
        
        guard let targetDate else { return }
        
        selectedDate = targetDate
    }
    
    
    func groupByDay(_ sessions: [Session]) -> Dictionary<Date, [Session]> {
        return Dictionary(grouping: sessions) {
            Calendar.current.startOfDay(for: $0.startedAt)
        }
    }
    
    func average(_ sessions: [Session]) -> String {
        guard !sessions.isEmpty else { return "0:00" }
        
        let total = sessions.reduce(0) { $0 + $1.endedAt.timeIntervalSince($1.startedAt) }
        return Duration.seconds(total / Double(sessions.count)).formatted(.units(
            allowed: [.hours, .minutes, .seconds],
            width: .narrow
        ))
    }
    
    func dayTitle(_ date: Date = .now) -> String {
        let formatted = date.formatted(.dateTime.weekday().day().month(.abbreviated))
        
        if Calendar.current.isDateInToday(date) {
            return "Today - \(formatted)"
        }
        return formatted
    }
    
    /// The range the session list shows around `selectedDate`. `nil` means every session.
    var selectedInterval: DateInterval? {
        let component: Calendar.Component? = switch filteredBy {
        case .Day: .day
        case .Week: .weekOfYear
        case .Month: .month
        case .All: nil
        }

        guard let component else { return nil }

        return Calendar.current.dateInterval(of: component, for: selectedDate)
    }

    var selectionTitle: String {
        switch filteredBy {
        case .Day:
            return dayTitle(selectedDate)
        case .Week:
            guard let interval = selectedInterval else { return "" }

            let lastDay = Calendar.current.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
            let style = Date.FormatStyle().day().month(.abbreviated)
            return "\(interval.start.formatted(style)) – \(lastDay.formatted(style))"
        case .Month:
            return selectedDate.formatted(.dateTime.month(.wide).year())
        case .All:
            return "All sessions"
        }
    }

    func isInSelection(_ day: Date) -> Bool {
        guard let selectedInterval else { return false }

        return day >= selectedInterval.start && day < selectedInterval.end
    }

    func groupedByDay(_ sessions: [Session]) -> [(day: Date, sessions: [Session])] {
        return groupByDay(sessions)
            .map { (day: $0.key, sessions: $0.value.sorted { $0.startedAt > $1.startedAt }) }
            .sorted { $0.day > $1.day }
    }
}
