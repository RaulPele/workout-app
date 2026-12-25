//
//  HomeFirstWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - HomeFirstWorkoutView
/// Home before the first session: the dragon's egg and the next step towards hatching him. Build
/// a workout, or start one on the Watch once there is one. It's one view for both, so the egg
/// stays put when the first workout is saved.
struct HomeFirstWorkoutView: View {

    // MARK: - Properties
    let hasWorkouts: Bool
    let onCreate: () -> Void

    // MARK: - Computed Properties
    private var title: String {
        hasWorkouts ? "He's ready to hatch" : "Build your first workout"
    }

    private var message: String {
        hasWorkouts
            ? "Start a workout on your Apple Watch and log at least one set."
            : "Pick your exercises, sets and reps. Finish it on your Apple Watch and he hatches."
    }

    // MARK: - Body
    var body: some View {
        EmptyStateView(
            title: title,
            message: message,
            actionTitle: hasWorkouts ? nil : "Create a Workout",
            action: hasWorkouts ? nil : onCreate
        ) {
            HomeEggView()
        }
    }
}

// MARK: - HomeEggView
/// The egg, wearing nothing yet. There's no streak to show, so he's kept warm enough to be awake
/// rather than asleep at the heat of a streak that ended. A tap makes him hop.
private struct HomeEggView: View {
    private let dragon = Dragon(
        stage: .egg,
        heat: StreakHeat(value: 50),
        outfit: DragonOutfit(headwear: .none, neckwear: .none)
    )

    var body: some View {
        DragonView(dragon: dragon, size: 240, isPokable: true)
            // The egg is shorter than a grown dragon: this takes back the room above him.
            .padding(.top, -56)
            .background {
                DragonGlowView(heat: dragon.heat, opacity: 0.18)
                    .frame(width: 376, height: 336)
            }
    }
}

// MARK: - Previews
#Preview("No workouts") {
    HomeFirstWorkoutView(hasWorkouts: false) {}
        .background(Color.appBackground)
}

#Preview("No sessions") {
    HomeFirstWorkoutView(hasWorkouts: true) {}
        .background(Color.appBackground)
}
