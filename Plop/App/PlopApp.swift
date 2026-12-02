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
    @State private var router: AppRouter
    @State private var settings: SettingService
    @State private var timer: TimerService
    @State private var notifications: NotificationService
    
    init() {
        let notifications = NotificationService()
        let alarms = NudgeAlarmService()
        let settings = SettingService(notifications: notifications, alarms: alarms)
        let timer = TimerService(settings: settings, alarms: alarms)

        self.settings = settings
        self.notifications = notifications
        self.timer = timer
        self.router = AppRouter(timer: timer)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(timer)
                .environment(settings)
                .environment(notifications)
                .environment(router)
                .tint(Theme.Colors.mintDeep)
                .fontDesign(.rounded)
        }
        .modelContainer(for: Session.self)
    }
}
