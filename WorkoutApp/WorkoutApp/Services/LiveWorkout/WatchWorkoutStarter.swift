//
//  WatchWorkoutStarter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Combine
import Foundation
import HealthKit
import Observation

// MARK: - WatchWorkoutStarter
/// Opens the Watch app, and sends it the workout to start. Opening it only says that there is one, so the workout
/// goes with what the Watch gets anyway.
@MainActor
@Observable
final class WatchWorkoutStarter: WatchWorkoutStarting {

    // MARK: - Properties
    private(set) var refusal: WorkoutStartRefusal?

    @ObservationIgnored private let watchCommunicator: any WatchCommunicatorProtocol
    @ObservationIgnored private let watchWorkout: WatchWorkout
    @ObservationIgnored private let healthStore = HKHealthStore()
    @ObservationIgnored private var currentID: WorkoutStartRequest.ID?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()
    @ObservationIgnored private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WatchWorkoutStarter.self)
    )

    /// Launch argument of the device tests that need the workout on the iPhone.
    private static let startsHereKey = "startsOnThisIPhone"

    // MARK: - Computed Properties
    var isAvailable: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: Self.startsHereKey) { return false }
        #endif
        return watchCommunicator.isWatchAppInstalled
    }

    // MARK: - Initializers
    init(watchCommunicator: any WatchCommunicatorProtocol, watchWorkout: WatchWorkout) {
        self.watchCommunicator = watchCommunicator
        self.watchWorkout = watchWorkout
        watchCommunicator.startRefusalPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] refusal in
                MainActor.assumeIsolated {
                    self?.refusal = refusal
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    func start(_ workout: Workout, isFreestyle: Bool) -> WorkoutStartRequest.ID {
        let request = WorkoutStartRequest(
            workout: workout,
            isFreestyle: isFreestyle,
            withdrawnIDs: watchWorkout.withdrawnStartIDs
        )
        refusal = nil
        currentID = request.id
        watchCommunicator.setStartRequest(request)
        Task { await openWatchApp() }
        return request.id
    }

    func stopWaiting(for id: WorkoutStartRequest.ID) {
        guard id == currentID else { return }
        currentID = nil
        watchCommunicator.setStartRequest(nil)
    }

    func giveUp(on id: WorkoutStartRequest.ID) {
        watchWorkout.withdrawStart(id)
        stopWaiting(for: id)
    }

    // MARK: - Private Methods
    /// Failing isn't the end of it: when the app is open already, the workout gets there without this.
    private func openWatchApp() async {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        do {
            try await healthStore.startWatchApp(toHandle: configuration)
        } catch {
            logger.error("Couldn't open the Watch app: \(error.localizedDescription)")
        }
    }
}
