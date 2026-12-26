//
//  InboxSessionDelivery.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation
import UIKit

// MARK: - InboxSessionDelivery
/// Saves workouts run on this iPhone through the same inbox as the Watch's.
///
/// A workout is on disk before Apple Health is asked to save it, and is replaced by the version with Health's
/// numbers afterwards. So the logged sets survive Health taking its time on a locked iPhone, or the app being
/// closed meanwhile: then the inbox saves them at the next launch.
@MainActor
final class InboxSessionDelivery: WorkoutSessionDelivering {

    // MARK: - Properties
    private let inbox: WorkoutSessionInbox
    private var backgroundTaskID = UIBackgroundTaskIdentifier.invalid
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: InboxSessionDelivery.self)
    )

    // MARK: - Initializers
    init(inbox: WorkoutSessionInbox) {
        self.inbox = inbox
    }

    // MARK: - WorkoutSessionDelivering
    func hold(_ session: WorkoutSession) -> Bool {
        do {
            try inbox.hold(session)
            return true
        } catch {
            logger.error("Failed to hold workout session \(session.id): \(error.localizedDescription)")
            return false
        }
    }

    func deliver(_ session: WorkoutSession) {
        beginBackgroundTask()

        let isStored: Bool
        do {
            try inbox.store(session)
            isStored = true
        } catch {
            logger.error("Failed to persist workout session \(session.id) to the inbox: \(error.localizedDescription)")
            isStored = false
        }
        inbox.release(session.id)

        Task {
            await inbox.drain()
            if !isStored {
                await saveDirectly(session)
            }
            endBackgroundTask()
        }
    }

    // MARK: - Private Methods
    private func saveDirectly(_ session: WorkoutSession) async {
        do {
            try await inbox.saveDirectly(session)
        } catch {
            logger.error("Failed to save workout session \(session.id): \(error.localizedDescription)")
        }
    }

    /// The workout's session is about to end, and it's what keeps the app running on a locked iPhone.
    private func beginBackgroundTask() {
        endBackgroundTask()
        backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: "Save workout") { [weak self] in
            MainActor.assumeIsolated {
                self?.endBackgroundTask()
            }
        }
    }

    private func endBackgroundTask() {
        guard backgroundTaskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundTaskID)
        backgroundTaskID = .invalid
    }
}
