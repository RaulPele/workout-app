//
//  ExerciseListEmptyStateView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListEmptyStateView
/// In the exercise list's place when it has nothing to show.
struct ExerciseListEmptyStateView: View {

    // MARK: - Properties
    let state: ExerciseListEmptyState
    @Binding var filter: ExerciseListFilter
    /// Opens New Exercise with this name filled in, which can be empty.
    let onCreate: (String) -> Void

    // MARK: - Body
    var body: some View {
        EmptyStateView(
            title: state.title,
            message: state.message,
            systemImage: state.systemImage,
            actionTitle: state.actionTitle,
            actionSystemImage: isCreatingFromSearch ? "plus" : nil,
            action: act
        )
    }

    // MARK: - Private
    private var isCreatingFromSearch: Bool {
        if case .noMatch = state { return true }
        return false
    }

    private func act() {
        switch state {
        case .noneOfYourOwn: onCreate("")
        case .noMatch(let query): onCreate(ExerciseListEmptyState.exerciseName(from: query))
        case .filteredOut(_, let wider, _): filter = wider
        }
    }
}
