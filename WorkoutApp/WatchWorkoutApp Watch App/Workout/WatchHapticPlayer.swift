//
//  WatchHapticPlayer.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 25.12.2026.
//

import WatchKit

// MARK: - WatchHapticPlayer
struct WatchHapticPlayer: WorkoutHapticPlaying {

    // MARK: - Public Methods
    func play(_ haptic: WorkoutHaptic) {
        WKInterfaceDevice.current().play(haptic.watchHaptic)
    }
}

// MARK: - WorkoutHaptic WKHapticType
private extension WorkoutHaptic {
    var watchHaptic: WKHapticType {
        switch self {
        case .start: .start
        case .stop: .stop
        case .success: .success
        case .failure: .failure
        }
    }
}
