//
//  WatchSetView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchSetView
/// The set that's being done on the Watch: the exercise, its sets so far, and what to aim for.
struct WatchSetView: View {

    // MARK: - Properties
    let viewModel: PhoneWorkoutViewModel

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.exercise?.name ?? viewModel.workoutName)
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exerciseName)

                Text(viewModel.setText)
                    .appFont(.title)
                    .monospacedDigit()
                    .foregroundStyle(.textSecondary)
                    .accessibilityIdentifier(PhoneWorkoutAccessibilityID.setTitle)

                SetSegmentsView(loggedSets: viewModel.loggedSets, plannedSetCount: viewModel.plannedSetCount)
            }

            if viewModel.targetText != nil || viewModel.lastTimeSet != nil {
                SetTargetTilesView(target: viewModel.targetText, lastTime: viewModel.lastTimeSet)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
