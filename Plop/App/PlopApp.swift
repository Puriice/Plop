//
//  plopApp.swift
//  plop
//
//  Created by Purinutt Amartayavis on 19/11/2569 BE.
//

import SwiftUI
import SwiftData

@main
struct PlopApp: App {
    @State private var settings: SettingService
    @State private var timer: TimerService
    @State private var notifications: NotificationService
    
    init() {
        let notifications = NotificationService()
        let settings = SettingService(notifications: notifications)
        
        self.settings = settings
        self.notifications = notifications
        timer = TimerService(settings: settings, notifications: notifications)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Theme.Colors.background.ignoresSafeArea()
                RootTabView(timer: timer)
                    .environment(timer)
                    .environment(settings)
                    .environment(notifications)
                    .tint(Theme.Colors.mintDeep)
                    .fontDesign(.rounded)
            }
        }
        .modelContainer(for: Session.self)
    }
}
