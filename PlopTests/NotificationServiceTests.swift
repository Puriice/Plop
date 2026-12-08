//
//  NotificationServiceTests.swift
//  PlopTests
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import Testing
import UserNotifications
@testable import Plop

@MainActor
struct NotificationServiceTests {
    let center = MockNotificationCenter()
    var sut: NotificationService { NotificationService(current: center) }

    // MARK: - requestNotificationPermissions

    @Test func requestPermissions_whenNotDeterminedAndGranted_requestsAlertSoundBadge() async throws {
        center.status = .notDetermined
        center.grantsAuthorization = true

        try await sut.requestNotificationPermissions()

        #expect(center.requestedOptions == [.alert, .sound, .badge])
    }

    @Test func requestPermissions_whenNotDeterminedAndRejected_throwsPermissionReject() async {
        center.status = .notDetermined
        center.grantsAuthorization = false

        await #expect(throws: NotificationError.permissionReject) {
            try await sut.requestNotificationPermissions()
        }
    }

    @Test func requestPermissions_whenDenied_throwsPermissionDeniedWithoutRequesting() async {
        center.status = .denied

        await #expect(throws: NotificationError.permissionDenied) {
            try await sut.requestNotificationPermissions()
        }
        #expect(center.requestedOptions == nil)
    }

    @Test(arguments: [UNAuthorizationStatus.authorized, .provisional, .ephemeral])
    func requestPermissions_whenAlreadyAllowed_doesNotRequest(status: UNAuthorizationStatus) async throws {
        center.status = status

        try await sut.requestNotificationPermissions()

        #expect(center.requestedOptions == nil)
    }

    // MARK: - isAuthorized

    @Test(arguments: [
        (UNAuthorizationStatus.authorized, true),
        (.provisional, true),
        (.ephemeral, true),
        (.denied, false),
        (.notDetermined, false),
    ])
    func isAuthorized(status: UNAuthorizationStatus, expected: Bool) async {
        center.status = status

        #expect(await sut.isAuthorized() == expected)
    }

    // MARK: - Reminder

    @Test func scheduleReminder_addsWeeklyRepeatingRequestForEveryWeekday() async throws {
        let date = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: 8, minute: 30)))

        try await sut.scheduleReminder(remindAt: date, skipToday: false)

        let triggers = try center.addedRequests.map {
            try #require($0.trigger as? UNCalendarNotificationTrigger)
        }

        #expect(center.addedRequests.count == 7)
        #expect(center.addedRequests.map(\.identifier) == (1...7).map { "notification.remindAt.weekday.\($0)" })
        #expect(triggers.map(\.dateComponents.weekday) == (1...7).map { $0 })
        for request in center.addedRequests {
            #expect(request.content.title == "Quick check-in")
            #expect(request.content.body == "Nothing recorded today. That's fine, just checking.")
            #expect(request.content.interruptionLevel == .passive)
        }
        for trigger in triggers {
            #expect(trigger.dateComponents.hour == 8)
            #expect(trigger.dateComponents.minute == 30)
            #expect(trigger.dateComponents.day == nil)
            #expect(trigger.repeats)
        }
    }

    @Test func scheduleReminder_whenSkipToday_leavesOutTodaysWeekday() async throws {
        let today = Calendar.current.component(.weekday, from: .now)

        try await sut.scheduleReminder(remindAt: .now, skipToday: true)

        let weekdays = center.addedRequests.compactMap {
            ($0.trigger as? UNCalendarNotificationTrigger)?.dateComponents.weekday
        }
        #expect(weekdays.count == 6)
        #expect(!weekdays.contains(today))
    }

    @Test func scheduleReminder_cancelsExistingRemindersFirst() async throws {
        try await sut.scheduleReminder(remindAt: .now, skipToday: false)

        #expect(center.removedIdentifiers.contains("notification.remindAt"))
        #expect(center.removedIdentifiers.count == 8)
    }

    @Test func scheduleReminder_whenCenterFails_rethrows() async {
        struct AddFailed: Error {}
        center.addError = AddFailed()

        await #expect(throws: AddFailed.self) {
            try await sut.scheduleReminder(remindAt: .now, skipToday: false)
        }
    }

    @Test func cancelReminder_removesWeekdayAndLegacyReminders() {
        sut.cancelReminder()

        #expect(center.removedIdentifiers == (1...7).map { "notification.remindAt.weekday.\($0)" } + ["notification.remindAt"])
    }
}
