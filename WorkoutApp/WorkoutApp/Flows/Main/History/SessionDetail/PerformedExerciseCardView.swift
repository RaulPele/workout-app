//
//  PerformedExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - PerformedExerciseCardView
/// One exercise from a session, always expanded: its name, sets and volume over the set table.
struct PerformedExerciseCardView: View {

    // MARK: - Properties
    let performedExercise: PerformedExercise

    /// "4 sets · 1,743 kg", or "3 of 4 sets · 1,232 kg" when it stopped short of the plan.
    private var summary: String {
        let logged = performedExercise.sets.count
        let planned = performedExercise.exercise.numberOfSets
        let sets = logged < planned
            ? "\(logged) of \(planned) sets"
            : "\(logged) \(logged == 1 ? "set" : "sets")"
        let volume = performedExercise.volume
        return volume > 0 ? "\(sets) · \(volume.volumeFormatted)" : sets
    }

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PerformedExerciseHeaderView(name: performedExercise.exercise.name, summary: summary)

            if performedExercise.sets.isEmpty {
                Text("No sets logged.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            } else {
                SetTableView(sets: performedExercise.sets)
            }
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 14) {
        ForEach(WorkoutSession.mockedHistory[0].performedExercises) { performedExercise in
            PerformedExerciseCardView(performedExercise: performedExercise)
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
