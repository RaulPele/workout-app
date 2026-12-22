//
//  MetricsPageView.swift
//  WatchWorkoutApp Watch App
//

import SwiftUI

struct MetricsPageView: View {

    // MARK: - Properties
    let viewModel: MetricsViewModel

    // MARK: - Body
    var body: some View {
        FittingScrollView {
            VStack(alignment: .leading) {
                TimelineView(
                    WorkoutTimelineSchedule(
                        startDate: viewModel.startDate,
                        isPaused: !viewModel.isRunning,
                        showsHundredths: true
                    )
                ) { context in
                    ElapsedTimeView(
                        elapsedTime: viewModel.elapsedTime(at: context.date),
                        style: .display,
                        showsHundredths: context.cadence == .live
                    )
                    .foregroundStyle(.accent)
                }

                HeartRateRow(heartRate: viewModel.heartRate)

                ActiveEnergyRow(energy: viewModel.activeEnergy)

                WorkoutSetsBar(loggedSetCount: viewModel.loggedSetCount, totalSetCount: viewModel.totalSetCount)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .scenePadding(.horizontal)
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    MetricsPageView(
        viewModel: MetricsViewModel(
            workoutManager: .preview(progress: WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now))
        )
    )
}
#endif
