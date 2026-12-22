//
//  WorkoutCardView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - WorkoutCardView
/// A workout in the Workouts list. The whole card is one button that starts it; the play symbol is
/// decoration.
struct WorkoutCardView: View {

    // MARK: - Properties
    let workout: Workout

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        NavigationLink(value: WatchWorkoutSessionRoute(workoutTemplate: workout)) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(workout.name)
                        .appFont(.cardTitle)
                        .foregroundStyle(.textPrimary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // The first thing to go when the text needs the width.
                    if !dynamicTypeSize.isAccessibilitySize {
                        Image(systemName: "play.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.textOnAccent, .accent)
                    }
                }

                // Under the symbol too, so the counts stay on one line at 40 mm.
                Text(workout.countsSummary)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 8)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 22))
        .tint(.surface)
        .accessibilityLabel(workout.name)
        .accessibilityValue(workout.countsSummary.replacing(" · ", with: ", "))
        .accessibilityHint("Starts the workout")
        .accessibilityIdentifier(WatchAccessibilityID.Workouts.row(named: workout.name))
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    NavigationStack {
        WorkoutCardView(workout: .mockedWorkoutTemplate)
    }
}
#endif
