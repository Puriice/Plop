//
//  AppRouter.swift
//  plop
//
//  Created by Purinutt Amartayavis on 19/11/2569 BE.
//
import Foundation
import Observation

struct NewSessionForm: Identifiable {
    let id = UUID()
    let date: Date
}

enum AppTab: Hashable {
    case home, calendar, history, stats
}

@Observable
final class AppRouter {
    private var timer: TimerService
    
    var selectedTab: AppTab = .home
    var isTimerPresented = false
    var isSettingsPresented = false
    var newSessionForm: NewSessionForm?
    
    
    var draft: Session? = nil
    
    init(timer: TimerService) {
        self.timer = timer
    }
    
    func startSession() {
        draft = nil
        isTimerPresented = true
        timer.start()
    }
    
    func feedback(with draft: Session) {
        self.draft = draft
    }
    
    func home() {
        isTimerPresented = false
    }
    
    func timerDismiss() {
        draft = nil
        timer.reset()
    }
    
    func openSetting() {
        isSettingsPresented = true
    }
    
    func closeSetting() {
        isSettingsPresented = false
    }
    
    func openInsertForm(date: Date) {
        newSessionForm = NewSessionForm(date: date)
    }
    
    func closeForm() {
        selectedTab = .calendar
        newSessionForm = nil
    }
}
