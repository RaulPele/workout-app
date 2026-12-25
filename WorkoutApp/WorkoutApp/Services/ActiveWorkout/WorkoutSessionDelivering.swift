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
    /// Called once per workout, also when Apple Health couldn't save it. `WorkoutManager` deletes its own copy
    /// of the logged sets and shows the summary as soon as this returns, so the session has to be safe by then.
    func deliver(_ session: WorkoutSession)
}

// MARK: - MockedWorkoutSessionDelivery
#if DEBUG
struct MockedWorkoutSessionDelivery: WorkoutSessionDelivering {
    func deliver(_ session: WorkoutSession) {}
}
#endif
