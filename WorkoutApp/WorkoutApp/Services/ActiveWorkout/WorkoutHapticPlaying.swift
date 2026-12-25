//
//  WorkoutHapticPlaying.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

// MARK: - Protocol
/// Plays the workout's haptics on the device that runs it.
@MainActor
protocol WorkoutHapticPlaying {
    func play(_ haptic: WorkoutHaptic)
}

// MARK: - MockedWorkoutHapticPlayer
#if DEBUG
struct MockedWorkoutHapticPlayer: WorkoutHapticPlaying {
    func play(_ haptic: WorkoutHaptic) {}
}
#endif
