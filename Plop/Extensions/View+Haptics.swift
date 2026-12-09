//
//  View+Haptics.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 9/12/2569 BE.
//

import SwiftUI

private struct HapticFeedback<T: Equatable>: ViewModifier {
    @Environment(SettingService.self) private var settings
    let feedback: SensoryFeedback
    let trigger: T

    func body(content: Content) -> some View {
        content.sensoryFeedback(feedback, trigger: trigger) { _, _ in
            settings.isHaptics
        }
    }
}

extension View {
    /// Plays `feedback` when `trigger` changes, only if Haptics is on in Settings.
    func hapticFeedback<T: Equatable>(
        _ feedback: SensoryFeedback,
        trigger: T
    ) -> some View {
        modifier(HapticFeedback(feedback: feedback, trigger: trigger))
    }
}
