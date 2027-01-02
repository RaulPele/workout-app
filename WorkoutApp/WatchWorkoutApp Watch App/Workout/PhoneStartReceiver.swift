//
//  PhoneStartReceiver.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation
import HealthKit

// MARK: - PhoneStartReceiver
/// Starts the workout that the iPhone asks for. Each start counts once, and only for a few seconds: see
/// `WorkoutStartRequest`.
@MainActor
final class PhoneStartReceiver {

    // MARK: - Properties
    private let phoneCommunicator: any PhoneCommunicatorProtocol
    private let workoutManager: WorkoutManager
    /// The last one that was looked at. The iPhone sends it again with every change of its workouts.
    private var handledID: WorkoutStartRequest.ID?
    private var listenTask: Task<Void, Never>?
    private var startTask: Task<Void, Never>?
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: PhoneStartReceiver.self)
    )

    /// For the last workout's screens to close. Opening the next one while they do leaves an empty screen.
    private static let closingTime: Duration = .seconds(0.7)

    // MARK: - Initializers
    init(phoneCommunicator: any PhoneCommunicatorProtocol, workoutManager: WorkoutManager) {
        self.phoneCommunicator = phoneCommunicator
        self.workoutManager = workoutManager
        listen()
    }

    // MARK: - Private Methods
    private func listen() {
        let requests = phoneCommunicator.startRequestPublisher.values
        listenTask = Task { [weak self] in
            for await request in requests {
                self?.receive(request)
            }
        }
    }

    /// - Parameter request: `nil` once the iPhone doesn't wait for one any more.
    private func receive(_ request: WorkoutStartRequest?) {
        guard let request else {
            startTask?.cancel() // does nothing to a workout that has started
            return
        }
        guard request.id != handledID else { return }
        handledID = request.id
        startTask?.cancel()
        startTask = Task {
            await start(request)
        }
    }

    private func start(_ request: WorkoutStartRequest) async {
        // The app may have been opened just for this, before it has looked for a workout to recover.
        await workoutManager.recoverActiveWorkoutIfNeeded()

        while workoutManager.lifecycle == .saving, isWanted(request) {
            try? await Task.sleep(for: .seconds(0.25))
        }
        guard isWanted(request), await makeRoom(for: request), isWanted(request) else { return }

        guard workoutManager.healthStore.authorizationStatus(for: .workoutType()) == .sharingAuthorized else {
            refuse(request, because: .noHealthAccess)
            return
        }
        logger.info("Starting a workout for the iPhone")
        await workoutManager.startWorkout(from: request)
        if case .failedToStart = workoutManager.lifecycle {
            refuse(request, because: .startFailed)
        }
    }

    private func isWanted(_ request: WorkoutStartRequest) -> Bool {
        !Task.isCancelled && !request.isExpired(at: .now)
    }

    /// Puts the last workout away, if it's over. Nothing is lost: it was sent to the iPhone before its summary
    /// could be closed.
    /// - Returns: `false` when there's a workout that has to stay.
    private func makeRoom(for request: WorkoutStartRequest) async -> Bool {
        switch workoutManager.lifecycle {
        case .idle:
            break
        case .finished, .saveFailed:
            workoutManager.dismissSummary()
            try? await Task.sleep(for: Self.closingTime)
        case .failedToStart:
            if workoutManager.progress?.loggedSetCount ?? 0 > 0 {
                workoutManager.putBackInterruptedWorkout()
            } else {
                workoutManager.discardWorkout()
            }
            try? await Task.sleep(for: Self.closingTime)
        case .starting, .active:
            guard workoutManager.isUnused(from: request.withdrawnIDs) else {
                logger.info("The iPhone asked for a workout while there's one running; showing it that one")
                workoutManager.showOnPhone()
                return false
            }
            workoutManager.discardActiveWorkout()
            try? await Task.sleep(for: Self.closingTime)
        case .saving:
            return false
        }

        guard workoutManager.interruptedProgress == nil else {
            refuse(request, because: .unfinishedWorkout)
            return false
        }
        return true
    }

    private func refuse(_ request: WorkoutStartRequest, because reason: WorkoutStartRefusal.Reason) {
        logger.error("Couldn't start the iPhone's workout: \(reason.rawValue)")
        phoneCommunicator.send(WorkoutStartRefusal(startID: request.id, reason: reason))
    }
}
