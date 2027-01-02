//
//  MockedWatchWorkoutStarter.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import Foundation
import Observation

// MARK: - MockedWatchWorkoutStarter
/// A Watch that never answers, or says why it can't start, for previews. Without one by default, so workouts start
/// on the iPhone.
@MainActor
@Observable
final class MockedWatchWorkoutStarter: WatchWorkoutStarting {

    // MARK: - Properties
    let isAvailable: Bool
    private(set) var refusal: WorkoutStartRefusal?
    @ObservationIgnored private let refusalReason: WorkoutStartRefusal.Reason?

    // MARK: - Initializers
    init(isAvailable: Bool = false, refusalReason: WorkoutStartRefusal.Reason? = nil) {
        self.isAvailable = isAvailable
        self.refusalReason = refusalReason
    }

    // MARK: - WatchWorkoutStarting
    func start(_ workout: Workout, isFreestyle: Bool) -> WorkoutStartRequest.ID {
        let id = UUID()
        refusal = refusalReason.map { WorkoutStartRefusal(startID: id, reason: $0) }
        return id
    }

    func stopWaiting(for id: WorkoutStartRequest.ID) {}

    func giveUp(on id: WorkoutStartRequest.ID) {}
}
