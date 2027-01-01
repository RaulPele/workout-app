//
//  HomeFirstWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - HomeFirstWorkoutView
/// Home before the first session: the dragon's egg and the next step towards hatching him. Build
/// a workout, or start one once there is one. It's one view for both, so the egg stays put when the
/// first workout is saved.
struct HomeFirstWorkoutView: View {

    // MARK: - Step
    enum Step: Equatable {
        case create
        /// `nil` when there's no workout to offer, e.g. while one is running.
        case start(workoutName: String?)
    }

    // MARK: - Properties
    let step: Step
    /// Creates or starts the workout.
    let onAction: () -> Void
    /// `nil` while a workout is running.
    var onStartFreestyle: (() -> Void)?

    // MARK: - Computed Properties
    private var title: String {
        switch step {
        case .create: "Build your first workout"
        case .start: "He's ready to hatch"
        }
    }

    private var message: String {
        switch step {
        case .create: "Pick your exercises, sets and reps. Finish it and he hatches."
        case .start: "Start a workout here or on your Apple Watch, and log at least one set."
        }
    }

    private var actionTitle: String? {
        switch step {
        case .create: "Create a Workout"
        case .start(let workoutName): workoutName.map { "Start \($0)" }
        }
    }

    // MARK: - Body
    var body: some View {
        EmptyStateView(
            title: title,
            message: message,
            actionTitle: actionTitle,
            action: onAction,
            secondaryActionTitle: "Start Freestyle",
            secondaryAction: onStartFreestyle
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
    HomeFirstWorkoutView(step: .create) {}
        .background(Color.appBackground)
}

#Preview("No sessions") {
    HomeFirstWorkoutView(step: .start(workoutName: "Push Day")) {}
        .background(Color.appBackground)
}
