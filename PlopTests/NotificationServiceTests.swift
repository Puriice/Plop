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
final class MockNotificationCenter: UserNotificationCenter {
    var status: UNAuthorizationStatus = .notDetermined
    var grantsAuthorization = true
    var addError: Error?

    private(set) var requestedOptions: UNAuthorizationOptions?
    private(set) var addedRequests: [UNNotificationRequest] = []
    private(set) var removedIdentifiers: [String] = []

    func authorizationStatus() async -> UNAuthorizationStatus { status }

    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool {
        requestedOptions = options
        return grantsAuthorization
    }

    func add(_ request: UNNotificationRequest) async throws {
        if let addError { throw addError }
        addedRequests.append(request)
    }

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        removedIdentifiers.append(contentsOf: identifiers)
    }
}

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

    // MARK: - Nudge

    @Test func scheduleNudge_addsOneShotTimeIntervalRequest() async throws {
        try await sut.scheduleNudge(in: 120, nudgeDuration: .seconds(600))

        let request = try #require(center.addedRequests.first)
        let trigger = try #require(request.trigger as? UNTimeIntervalNotificationTrigger)

        #expect(center.addedRequests.count == 1)
        #expect(request.identifier == "notification.nudge")
        #expect(request.content.title == "Time to wrap up?")
        #expect(request.content.body == "You've been in there for 10 minutes. Tap Done when you're ready.")
        #expect(request.content.interruptionLevel == .active)
        #expect(trigger.timeInterval == 120)
        #expect(trigger.repeats == false)
    }

    @Test func scheduleNudge_whenCenterFails_rethrows() async {
        struct AddFailed: Error {}
        center.addError = AddFailed()

        await #expect(throws: AddFailed.self) {
            try await sut.scheduleNudge(in: 60, nudgeDuration: .seconds(60))
        }
    }

    @Test func cancelNudge_removesOnlyNudge() {
        sut.cancelNudge()

        #expect(center.removedIdentifiers == ["notification.nudge"])
    }

    // MARK: - Reminder

    @Test func scheduleReminder_addsDailyRepeatingCalendarRequest() async throws {
        let date = try #require(Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: 8, minute: 30)))

        try await sut.scheduleReminder(remindAt: date)

        let request = try #require(center.addedRequests.first)
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)

        #expect(center.addedRequests.count == 1)
        #expect(request.identifier == "notification.remindAt")
        #expect(request.content.title == "Quick check-in")
        #expect(request.content.body == "Nothing recorded today. That's fine, just checking.")
        #expect(request.content.interruptionLevel == .passive)
        #expect(trigger.dateComponents.hour == 8)
        #expect(trigger.dateComponents.minute == 30)
        #expect(trigger.dateComponents.day == nil)
        #expect(trigger.repeats)
    }

    @Test func scheduleReminder_whenCenterFails_rethrows() async {
        struct AddFailed: Error {}
        center.addError = AddFailed()

        await #expect(throws: AddFailed.self) {
            try await sut.scheduleReminder(remindAt: .now)
        }
    }

    @Test func cancelReminder_removesOnlyReminder() {
        sut.cancelReminder()

        #expect(center.removedIdentifiers == ["notification.remindAt"])
    }

    // MARK: - Identifiers

    @Test func nudgeAndReminder_useDistinctIdentifiers() async throws {
        try await sut.scheduleNudge(in: 60, nudgeDuration: .seconds(60))
        try await sut.scheduleReminder(remindAt: .now)

        let ids = center.addedRequests.map(\.identifier)
        #expect(Set(ids).count == 2)
    }
}
