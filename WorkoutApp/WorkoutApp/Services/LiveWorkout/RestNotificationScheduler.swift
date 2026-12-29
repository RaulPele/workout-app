//
//  RestNotificationScheduler.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import UIKit
import UserNotifications

// MARK: - RestNotificationScheduler
/// The rest alert on the iPhone: a notification with a sound. iOS shows it only while the app isn't in front,
/// and also when the app is suspended or gone.
@MainActor
final class RestNotificationScheduler: RestAlertScheduling {

    // MARK: - Properties
    private let center = UNUserNotificationCenter.current()
    /// The latest change. Each waits for the one before it, so a cancelled alert can't be added afterwards.
    private var latestChange: Task<Void, Never>?
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: RestNotificationScheduler.self)
    )

    /// There's one rest at a time. Fixed, so an alert set before a crash can still be replaced or cancelled.
    private static let identifier = "rest.end"

    // MARK: - Initializers
    init() {
        Task { [center] in
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification).map({ _ in }) {
                center.removeDeliveredNotifications(withIdentifiers: [Self.identifier])
            }
        }
    }

    // MARK: - RestAlertScheduling
    func schedule(for progress: WorkoutProgress) {
        let restEnd = Date.now.addingTimeInterval(progress.restRemaining(at: .now))
        let content = makeContent(for: progress)
        change { [weak self] in
            await self?.add(content, at: restEnd)
        }
    }

    func cancel() {
        change {}
    }

    // MARK: - Private Methods
    /// Takes the current alert away, then runs `next` unless another change came in meanwhile.
    private func change(_ next: @escaping @MainActor () async -> Void) {
        let previousChange = latestChange
        previousChange?.cancel()
        latestChange = Task { [center] in
            await previousChange?.value
            center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
            center.removeDeliveredNotifications(withIdentifiers: [Self.identifier])
            guard !Task.isCancelled else { return }
            await next()
        }
    }

    /// Asks for permission the first time; after that the system answers without asking.
    private func add(_ content: UNNotificationContent, at restEnd: Date) async {
        do {
            guard try await center.requestAuthorization(options: [.alert, .sound]) else { return }
            // The question can have been open for a while.
            let remaining = restEnd.timeIntervalSinceNow
            guard !Task.isCancelled, remaining > 0 else { return }

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: remaining, repeats: false)
            try await center.add(UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger))
        } catch {
            logger.error("Failed to set the rest alert: \(error.localizedDescription)")
        }
    }

    /// "Rest is over", "Bench Press · set 3 · 6 reps". A freestyle workout has no target: "Bench Press · set 3".
    private func makeContent(for progress: WorkoutProgress) -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "Rest is over"
        if let exercise = progress.currentExercise {
            let reps = exercise.setData.reps
            let target = progress.isFreestyle ? "" : " · \(reps) \(reps == 1 ? "rep" : "reps")"
            content.body = "\(exercise.name) · set \(progress.currentSetNumber)\(target)"
        }
        content.sound = .default
        return content
    }
}
