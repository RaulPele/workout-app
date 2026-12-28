//
//  WorkoutSessionDelivering.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

// MARK: - Protocol
/// Takes a finished workout to where it's kept.
@MainActor
protocol WorkoutSessionDelivering {
    /// Called when the workout is over, also when Apple Health couldn't save it. After `hold(_:)` it can come
    /// twice with the same ID, the second time with the numbers of a Health that answered late. `WorkoutManager` deletes its own copy
    /// of the logged sets and shows the summary as soon as this returns, so the session has to be safe by then.
    func deliver(_ session: WorkoutSession)

    /// Called when a workout with logged sets ends, before Apple Health saves it. Returns whether the session
    /// is now safe, even if the app never gets further. `deliver(_:)` follows with the same ID and Health's
    /// numbers, and replaces it.
    func hold(_ session: WorkoutSession) -> Bool
}

extension WorkoutSessionDelivering {
    /// Doesn't hold anything: the session is only delivered once Apple Health is done.
    func hold(_ session: WorkoutSession) -> Bool { false }
}

// MARK: - MockedWorkoutSessionDelivery
#if DEBUG
struct MockedWorkoutSessionDelivery: WorkoutSessionDelivering {
    func deliver(_ session: WorkoutSession) {}
}
#endif
