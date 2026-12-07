//
//  WorkoutTemplateDetailHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WorkoutTemplateDetailHeaderView
/// A workout's name, its counts and the muscles it trains. The screen shows the name here
/// instead of in the navigation bar.
struct WorkoutTemplateDetailHeaderView: View {

    // MARK: - Properties
    let workout: Workout

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.name)
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(workout.countsSummaryWithReps)
                    .monospacedDigit()
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }

            let muscles = workout.topMuscles(limit: 5)
            if !muscles.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(muscles, id: \.self) { muscle in
                        PillView(text: muscle.displayName, style: .accent, isMonospaced: false)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
