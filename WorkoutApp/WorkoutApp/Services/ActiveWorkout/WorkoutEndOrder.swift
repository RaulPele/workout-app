//
//  WorkoutEndOrder.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

// MARK: - WorkoutEndOrder
/// What happens first when a workout ends.
enum WorkoutEndOrder {
    /// End the workout session, then save to Apple Health. The Watch's order, tuned on real devices.
    case sessionFirst
    /// Save to Apple Health, then end the session. For the iPhone: the session is what keeps the app running
    /// on a locked phone, so the app could be suspended before it has saved.
    case saveFirst
}
