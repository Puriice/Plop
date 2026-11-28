//
//  NotificationService.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 28/11/2569 BE.
//
import Foundation
import UserNotifications


@Observable
final class NotificationService {
    private let current: UNUserNotificationCenter
    
    
    init(current: UNUserNotificationCenter = .current()) {
        self.current = current
    }
    
    func requestNotificationPermissions() async throws {
        let settings = await current.notificationSettings()
        
        switch settings.authorizationStatus {
        case .notDetermined:
            let granted = try await current.requestAuthorization(options: [.alert, .sound, .badge])
            if !granted {
                throw NotificationError.permissionReject
            }
        case .denied:
            throw NotificationError.permissionDenied
        case .authorized, .provisional, .ephemeral:
            return
        @unknown default:
            throw NotificationError.unknown
        }
    }
    
    func isAuthorized() async ->  Bool {
        let settings = await current.notificationSettings()
            
        return switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            true
        default:
            false
        }
    }
    
    func scheduleNotificationIn(id: String, seconds: TimeInterval, repeats: Bool = false, title: String, body: String) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.interruptionLevel = .active
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: repeats)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        try await current.add(request)
    }
    
    func scheduleNotificationAt(id: String, date: Date, repeats: Bool = false, title: String, body: String) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.interruptionLevel = .passive
        
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        try await current.add(request)
    }
    
    func cancelPendingNotification(ids: [String]) {
        current.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
