//
//  Session+LoggedToday.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 9/12/2569 BE.
//

import Foundation
import SwiftData

extension Session {
    static func hasLogged(on day: Date = .now, in context: ModelContext) -> Bool {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return false }

        let descriptor = FetchDescriptor<Session>(
            predicate: #Predicate { $0.startedAt >= start && $0.startedAt < end && !$0.draft }
        )
        return ((try? context.fetchCount(descriptor)) ?? 0) > 0
    }
}
