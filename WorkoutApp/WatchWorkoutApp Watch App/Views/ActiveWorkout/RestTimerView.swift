//
//  RestTimerView.swift
//  WatchWorkoutApp Watch App
//

import SwiftUI

struct RestTimerView: View {

    // MARK: - Properties
    let viewModel: ExerciseTrackingViewModel

    // MARK: - Body
    var body: some View {
        TimelineView(.periodic(from: viewModel.restStartDate ?? .now, by: 1.0)) { context in
            // What comes next is the first thing to go when large text leaves no room for it.
            FittingScrollView(variants: [true, false]) { showsNextSet in
                VStack {
                    RestRingView(
                        remaining: viewModel.restRemaining(at: context.date),
                        duration: viewModel.restDuration,
                        progress: viewModel.restProgress(at: context.date)
                    )
                    .frame(maxHeight: .infinity)

                    if showsNextSet {
                        Text(viewModel.nextSetSummary)
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    Button("Skip", action: viewModel.skipRest)
                        .buttonStyle(.secondaryAction)
                        .dimmedInAlwaysOn()
                        .accessibilityLabel("Skip rest")
                        .accessibilityIdentifier(WatchAccessibilityID.Rest.skip)
                }
                .frame(maxWidth: .infinity)
                .scenePadding(.horizontal)
            }
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    var progress = WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now)
    _ = progress.logSet(reps: 12, weight: 60, at: .now)
    return RestTimerView(
        viewModel: ExerciseTrackingViewModel(workoutManager: .preview(progress: progress), workoutLibrary: .preview)
    )
}
#endif
