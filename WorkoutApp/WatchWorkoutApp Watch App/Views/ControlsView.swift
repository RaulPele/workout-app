//
//  ControlsView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI

struct ControlsView: View {

    // MARK: - Properties
    let viewModel: ControlsViewModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        FittingScrollView {
            VStack {
                VStack(alignment: .leading) {
                    Text(viewModel.workoutName)
                        .appFont(.headline)
                        .foregroundStyle(.textSecondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                        .accessibilityAddTraits(.isHeader)

                    TimelineView(
                        WorkoutTimelineSchedule(startDate: viewModel.startDate, isPaused: !viewModel.isRunning)
                    ) { context in
                        ElapsedTimeView(elapsedTime: viewModel.elapsedTime(at: context.date), style: .stat)
                            .foregroundStyle(.textPrimary)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                HStack {
                    WorkoutControlButton(
                        title: "End",
                        systemImage: "xmark",
                        tint: .danger,
                        accessibilityID: WatchAccessibilityID.Controls.end,
                        action: viewModel.end
                    )

                    WorkoutControlButton(
                        title: viewModel.isRunning ? "Pause" : "Resume",
                        systemImage: viewModel.isRunning ? "pause.fill" : "play.fill",
                        tint: .accent,
                        accessibilityID: viewModel.isRunning
                            ? WatchAccessibilityID.Controls.pause
                            : WatchAccessibilityID.Controls.resume,
                        action: viewModel.togglePause
                    )
                }
            }
            .scenePadding(.horizontal)
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    ControlsView(
        viewModel: ControlsViewModel(
            workoutManager: .preview(progress: WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now))
        )
    )
}
#endif
