//
//  SummaryView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI

/// The sheet that ends a workout: saving, then the summary or why it wasn't saved.
struct SummaryView: View {

    private enum Content: Equatable {
        case saving
        case saved(WorkoutSummary)
        case notSaved(hasLoggedSets: Bool)
    }

    // MARK: - Properties
    @Environment(WorkoutManager.self) private var workoutManager
    @Environment(WorkoutLibrary.self) private var workoutLibrary
    /// Held here because Done resets the workout: without it the sheet would go back to "Saving workout"
    /// while it closes.
    @State private var content: Content = .saving

    // MARK: - Body
    var body: some View {
        Group {
            switch content {
            case .saving:
                LoadingMessageView(message: "Saving workout", accessibilityID: WatchAccessibilityID.Summary.saving)

            case .saved(let summary):
                WorkoutSummaryView(
                    summary: summary,
                    healthStore: workoutManager.healthStore,
                    onDone: workoutManager.dismissSummary
                )

            case .notSaved(let hasLoggedSets):
                SaveFailedView(hasLoggedSets: hasLoggedSets, onDone: workoutManager.dismissSummary)
            }
        }
        .toolbar(content == .saving ? .hidden : .automatic, for: .navigationBar)
        .interactiveDismissDisabled(content == .saving)
        // Activity rings always go on black, and a sheet lets the screen under it through.
        .presentationBackground(.appBackground)
        .onChange(of: workoutManager.lifecycle, initial: true) { _, lifecycle in
            update(for: lifecycle)
        }
    }

    // MARK: - Private Methods
    private func update(for lifecycle: WorkoutLifecycle) {
        switch lifecycle {
        case .saving:
            content = .saving
        case .finished:
            content = .saved(workoutManager.summary(trainingHistory: workoutLibrary.trainingHistory))
        case .saveFailed:
            content = .notSaved(hasLoggedSets: !workoutManager.exercisesToSave.isEmpty)
        case .idle, .starting, .failedToStart, .active:
            break
        }
    }
}
