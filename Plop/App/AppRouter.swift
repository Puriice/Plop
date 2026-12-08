//
//  AppRouter.swift
//  plop
//
//  Created by Purinutt Amartayavis on 19/11/2569 BE.
//
import Foundation
import Observation

enum AppTab: Hashable {
    case home, calendar, stats
}

@Observable
final class AppRouter {
    private var timer: TimerService
    
    var selectedTab: AppTab = .home
    var isTimerPresented = false
    var isSettingsPresented = false
    
    
    var draft: Session? = nil
    var editing: Session? = nil
    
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
    
    func openEditForm(session: Session) {
        editing = session
    }
    
    func closeEditForm() {
        selectedTab = .calendar
        editing = nil
    }
}
