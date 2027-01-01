//
//  ExerciseTrackingView.swift
//  WatchWorkoutApp Watch App
//

import SwiftUI

struct ExerciseTrackingView: View {

    // MARK: - Properties
    @Bindable var viewModel: ExerciseTrackingViewModel

    // MARK: - Body
    var body: some View {
        ZStack {
            if viewModel.exercise == nil {
                NoExercisesView()
            } else {
                switch viewModel.phase {
                case .active:
                    ActiveSetView(viewModel: viewModel)
                        .transition(.opacity)

                case .resting:
                    RestTimerView(viewModel: viewModel)
                        .transition(.opacity)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut(duration: 0.3), value: viewModel.phase)
        .sheet(isPresented: $viewModel.showingLogSheet, onDismiss: viewModel.logSheetDidDismiss) {
            LogSetView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingSwapSheet) {
            SwapExerciseView(exercises: viewModel.remainingExercises, onSelect: viewModel.swap(to:))
        }
        .onChange(of: viewModel.currentSetID) { _, _ in
            viewModel.workoutDidChange()
        }
        .onChange(of: viewModel.isInProgress) { _, _ in
            viewModel.workoutDidChange()
        }
    }
}

// MARK: - Previews
#if DEBUG
@MainActor
private func previewTrackingView(completedSets: Int = 0, resting: Bool = false) -> some View {
    var progress = WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now)
    for _ in 0..<completedSets {
        _ = progress.logSet(reps: 5, weight: 70, at: .now)
        progress.finishRest(at: .now)
    }
    if resting {
        _ = progress.logSet(reps: 12, weight: 60, at: .now)
    }
    let workoutManager = WorkoutManager.preview(progress: progress)

    return ExerciseTrackingView(
        viewModel: ExerciseTrackingViewModel(workoutManager: workoutManager, workoutLibrary: .preview)
    )
    .environment(workoutManager)
}

#Preview("Active - Set 1") {
    previewTrackingView()
}

#Preview("Active - Set 2") {
    previewTrackingView(completedSets: 1)
}

#Preview("Rest Timer") {
    previewTrackingView(resting: true)
}
#endif
