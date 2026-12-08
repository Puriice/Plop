//
//  NotificationProtocol.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//
import Foundation

protocol NotificationManager {
    func requestNotificationPermissions() async throws
    func isAuthorized() async -> Bool
    
    func scheduleReminder(remindAt: Date, skipToday: Bool) async throws
    func cancelReminder()
}
