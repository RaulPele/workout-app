//
//  ActiveSetView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - ActiveSetView
/// The set to do now: which exercise, which set, how many reps, and the button that logs it.
struct ActiveSetView: View {

    // MARK: - Properties
    let viewModel: ExerciseTrackingViewModel

    // MARK: - Body
    var body: some View {
        FittingScrollView(variants: SetTargetSize.allCases) { size in
            ActiveSetContent(viewModel: viewModel, size: size)
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    ActiveSetView(
        viewModel: ExerciseTrackingViewModel(
            workoutManager: .preview(progress: WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now)),
            workoutLibrary: .preview
        )
    )
}
#endif
