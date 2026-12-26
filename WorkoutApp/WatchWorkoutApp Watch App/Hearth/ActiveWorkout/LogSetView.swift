//
//  LogSetView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - LogSetView
/// The sheet that logs a set. The Crown or − and + change the outlined field; tapping the other field
/// switches to it. Closing the sheet logs nothing.
struct LogSetView: View {

    // MARK: - Properties
    let viewModel: ExerciseTrackingViewModel

    @FocusState private var focusedField: LogSetContent.Field?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        // The Crown hint is the first thing to go when the height runs out.
        FittingScrollView(variants: dynamicTypeSize.isAccessibilitySize ? [false] : [true, false]) { showsHint in
            LogSetContent(viewModel: viewModel, focusedField: $focusedField, showsHint: showsHint)
        }
        .navigationTitle("Set \(viewModel.currentSet)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            focusedField = .reps
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    NavigationStack {
        LogSetView(
            viewModel: ExerciseTrackingViewModel(
                workoutManager: .preview(progress: WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now)),
                workoutLibrary: .preview
            )
        )
    }
}
#endif
