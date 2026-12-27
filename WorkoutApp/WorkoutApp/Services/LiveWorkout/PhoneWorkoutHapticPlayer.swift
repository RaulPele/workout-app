//
//  PhoneWorkoutHapticPlayer.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import UIKit

// MARK: - PhoneWorkoutHapticPlayer
/// The workout's haptics on the iPhone. iOS only plays them while the app is in front.
struct PhoneWorkoutHapticPlayer: WorkoutHapticPlaying {

    // MARK: - Public Methods
    func play(_ haptic: WorkoutHaptic) {
        switch haptic {
        case .start:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .stop:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .failure:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
}
