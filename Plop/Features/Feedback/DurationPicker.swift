//
//  DurationPicker.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 8/12/2569 BE.
//


import SwiftUI

struct DurationPicker: View {
    static let fullDay: ClosedRange<TimeInterval> = 0...(24 * 3600 - 1)

    @Binding var duration: TimeInterval
    var range: ClosedRange<TimeInterval> = fullDay
    /// Shows hours past 23 as the next day's clock hours (24 as 00, 25 as 01, ...).
    var wrapsHours = false

    var body: some View {
        let total = Int(duration)
        let lower = max(0, Int(range.lowerBound))
        let upper = max(lower, Int(range.upperBound))

        HStack(spacing: 0) {
            wheel(
                unit: 3600,
                modulo: .max,
                from: lower / 3600,
                to: upper / 3600,
                labelModulo: wrapsHours ? 24 : .max
            )
            wheel(
                unit: 60,
                modulo: 60,
                from: total / 3600 == lower / 3600 ? lower / 60 % 60 : 0,
                to: total / 3600 == upper / 3600 ? upper / 60 % 60 : 59
            )
            wheel(
                unit: 1,
                modulo: 60,
                from: total / 60 == lower / 60 ? lower % 60 : 0,
                to: total / 60 == upper / 60 ? upper % 60 : 59
            )
        }
    }

    private func wheel(
        unit: Int,
        modulo: Int,
        from first: Int,
        to last: Int,
        labelModulo: Int = .max
    ) -> some View {
        Picker(
            "",
            selection: Binding(
                get: { Int(duration) / unit % modulo },
                set: { newValue in
                    let total = Int(duration)
                    let current = total / unit % modulo
                    let updated = TimeInterval(total + (newValue - current) * unit)
                    duration = min(max(updated, range.lowerBound), range.upperBound)
                }
            )
        ) {
            ForEach(first...last, id: \.self) { value in
                Text(value % labelModulo, format: .number.precision(.integerLength(2)))
                    .tag(value)
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
    }
}

extension Date {
    var secondsOfDay: TimeInterval {
        let parts = Calendar.current.dateComponents([.hour, .minute, .second], from: self)
        return TimeInterval(parts.hour! * 3600 + parts.minute! * 60 + parts.second!)
    }

    func settingSecondsOfDay(_ secondsOfDay: TimeInterval) -> Date {
        let seconds = Int(secondsOfDay)
        return Calendar.current.date(
            bySettingHour: seconds / 3600,
            minute: seconds / 60 % 60,
            second: seconds % 60,
            of: self
        ) ?? self
    }
}
