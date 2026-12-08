//
//  ContentView.swift
//  plop
//
//  Created by Purinutt Amartayavis on 19/11/2569 BE.
//

import SwiftUI
import SwiftData

struct RootTabView: View {
    var body: some View {
        ProtectedView {
            ContentView()
        }
    }
}

struct ContentView: View {
    @Environment(AppRouter.self) private var router: AppRouter
    @Environment(TimerService.self) private var timer
    @Environment(SettingService.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var router = router
        
        TabView (selection: $router.selectedTab) {
            HomeView()
                .tabItem{
                 Label(Tabs.homeString, systemImage: Tabs.homeIcon)
            }
            .tag(AppTab.home)
            CalendarView().tabItem {
                Label(Tabs.calendarString, systemImage: Tabs.calendarIcon)
            }.tag(AppTab.calendar)
            HistoryView().tabItem {
                Label(Tabs.historyString, systemImage: Tabs.historyIcon)
            }.tag(AppTab.history)
        }
        .fullScreenCover(isPresented: $router.isSettingsPresented) {
            NavigationStack {
                SettingView(service: settings)
            }
        }
        .fullScreenCover(isPresented: $router.isTimerPresented, onDismiss: router.timerDismiss) {
            NavigationStack {
                TimerView(timer: timer, router: router)
                    .navigationDestination(item: $router.draft) { draft in
                        FeedbackView(session: draft, back: router.home)
                    }
            }
        }
        .fullScreenCover(item: $router.newSessionForm) { form in
            NavigationStack {
                FeedbackView(initDate: form.date, back: router.closeForm)
            }
        }
        .task {
            guard timer.isRunning else { return }
            router.isTimerPresented = true
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            settings.refreshReminder(
                hasLoggedToday: Session.hasLogged(in: context)
            )
        }
    }

}

#Preview {
    let timer = TimerService()
    RootTabView()
        .environment(timer)
        .environment(SettingService())
        .environment(AppRouter(timer: timer))
        .modelContainer(Session.previewContainer())
}

