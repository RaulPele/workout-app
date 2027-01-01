//
//  RecentlyTrainedSectionView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - RecentlyTrainedSectionView
/// "Recently trained" at the top of the library: the exercises done most lately, newest first.
/// Rows open Exercise detail like every other library row; those in the library also keep Edit
/// and Delete in their context menu.
struct RecentlyTrainedSectionView: View {

    // MARK: - Properties
    let exercises: [RecentlyTrainedExercise]
    let onOpen: (ExerciseDefinition) -> Void
    let onEdit: (ExerciseDefinition) -> Void
    let onDelete: (ExerciseDefinition) -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ExerciseListSectionHeaderView(title: "Recently trained")

            RowsCardView(items: exercises) { exercise in
                ExerciseLibraryRowButton(
                    onOpen: { onOpen(exercise.definition) },
                    onEdit: exercise.isYours ? { onEdit(exercise.definition) } : nil,
                    onDelete: exercise.isYours ? { onDelete(exercise.definition) } : nil
                ) {
                    RecentlyTrainedRowView(exercise: exercise)
                }
            }
        }
    }
}

// MARK: - Previews
#Preview {
    let stats = WorkoutStats(sessions: SampleHistory.preview.sessions)
    let exercises = stats.exerciseHistories.prefix(3).map {
        RecentlyTrainedExercise(history: $0, item: ExerciseListItem(definition: $0.definition, isYours: true))
    }

    RecentlyTrainedSectionView(exercises: exercises, onOpen: { _ in }, onEdit: { _ in }, onDelete: { _ in })
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
