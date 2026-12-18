//
//  PerformedExerciseCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - PerformedExerciseCardView
/// One exercise from a session, always expanded: its name, sets and volume over the set table.
/// The header opens the exercise's progress (Exercise detail).
struct PerformedExerciseCardView: View {

    // MARK: - Properties
    let item: SessionExerciseItem
    let onOpen: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onOpen) {
                PerformedExerciseHeaderView(name: item.name, summary: item.summary)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHint("Shows your progress on this exercise")

            if item.sets.isEmpty {
                Text("No sets logged.")
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            } else {
                SetTableView(rows: item.sets)
            }
        }
        .cardStyle()
    }
}

// MARK: - Previews
#Preview {
    let session = WorkoutSession.mockedHistory[0]
    let stats = WorkoutStats(sessions: WorkoutSession.mockedHistory)

    ScrollView {
        VStack(spacing: 14) {
            ForEach(session.performedExercises.enumerated(), id: \.offset) { index, performedExercise in
                PerformedExerciseCardView(
                    item: SessionExerciseItem(
                        index: index,
                        performedExercise: performedExercise,
                        record: stats.record(of: performedExercise.exercise.definition, inSessionWithID: session.id)
                    ),
                    onOpen: {}
                )
            }
        }
        .padding(20)
    }
    .background(Color.appBackground)
}
