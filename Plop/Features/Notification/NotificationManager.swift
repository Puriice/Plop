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
    
    func scheduleNudge( in seconds: TimeInterval, nudgeDuration: Duration ) async throws
    func cancelNudge()
    
    func scheduleReminder(remindAt: Date) async throws
    func cancelReminder()
}
