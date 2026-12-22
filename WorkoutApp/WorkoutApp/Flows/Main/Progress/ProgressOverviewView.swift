//
//  ProgressOverviewView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ProgressOverviewView
/// The Progress tab's root: the title with "All sessions", the range control, the
/// fastest-improving lift, volume per week or month, and sets per muscle group.
/// (Named so it doesn't shadow SwiftUI's `ProgressView`.)
struct ProgressOverviewView: View {

    // MARK: - Properties
    @Bindable var viewModel: ProgressOverviewViewModel

    /// The scroll view's visible height, so empty states can sit in the middle of the screen.
    @State private var viewportHeight: CGFloat = 0

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ProgressHeaderView(onAllSessions: viewModel.handleAllSessionsTapped)

                if let content = viewModel.content {
                    if content.hasSessions {
                        StatsRangePickerView(selection: $viewModel.selectedRange)

                        if content.hasSessionsInRange {
                            ProgressInsightCardView(
                                insight: content.insight,
                                dragon: viewModel.dragon,
                                onOpen: viewModel.handleInsightTapped
                            )

                            ProgressVolumeCardView(chart: content.volumeChart, subtitle: content.range.lastPeriodTitle)

                            ProgressMuscleGroupsCardView(groups: content.muscleGroups, subtitle: content.range.lastPeriodTitle)
                        } else {
                            EmptyStateView(
                                title: content.emptyRangeTitle,
                                message: content.emptyRangeMessage,
                                systemImage: "calendar"
                            )
                            .frame(minHeight: viewportHeight * 0.55)
                        }
                    } else {
                        EmptyStateView(
                            title: "No progress yet",
                            message: "Finish a workout on your Apple Watch. Your volume, lifts and muscle groups show up here.",
                            systemImage: "chart.xyaxis.line"
                        )
                        .frame(minHeight: viewportHeight * 0.7)
                    }
                } else if viewModel.showsLoadError {
                    EmptyStateView(
                        title: "Couldn't load your progress",
                        message: viewModel.loadErrorMessage ?? "",
                        systemImage: "exclamationmark.triangle",
                        actionTitle: "Try Again",
                        action: { Task { await viewModel.reload() } }
                    )
                    .frame(minHeight: viewportHeight * 0.7)
                } else {
                    ProgressView()
                        .tint(.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: viewportHeight * 0.7)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.containerSize.height
        } action: { _, height in
            viewportHeight = height
        }
        .background(Color.appBackground)
        .animation(.snappy, value: viewModel.content?.hasSessionsInRange)
        // The header replaces the bar; the title still names this screen in the back menu.
        .navigationTitle("Progress")
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            await viewModel.reload()
        }
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview("With sessions") {
    NavigationStack {
        ProgressOverviewView(viewModel: ProgressOverviewViewModel(
            statsService: MockedWorkoutStatsService(),
            dragonRepository: MockedDragonStateRepository(),
            navigationManager: nil
        ))
    }
}

#Preview("A year") {
    NavigationStack {
        ProgressOverviewView(viewModel: ProgressOverviewViewModel(
            statsService: MockedWorkoutStatsService(sessions: SampleHistory(weeks: 52).sessions),
            dragonRepository: MockedDragonStateRepository(),
            navigationManager: nil
        ))
    }
}

#Preview("Nothing in the range") {
    let monthsAgo = Calendar.current.date(byAdding: .weekOfYear, value: -20, to: .now) ?? .now
    NavigationStack {
        ProgressOverviewView(viewModel: ProgressOverviewViewModel(
            statsService: MockedWorkoutStatsService(sessions: SampleHistory(weeks: 8, now: monthsAgo).sessions),
            dragonRepository: MockedDragonStateRepository(),
            navigationManager: nil
        ))
    }
}

#Preview("No lift trending up") {
    NavigationStack {
        ProgressOverviewView(viewModel: ProgressOverviewViewModel(
            statsService: MockedWorkoutStatsService(sessions: SampleHistory(weeks: 1).sessions),
            dragonRepository: MockedDragonStateRepository(),
            navigationManager: nil
        ))
    }
}

#Preview("Empty") {
    NavigationStack {
        ProgressOverviewView(viewModel: ProgressOverviewViewModel(
            statsService: MockedWorkoutStatsService(sessions: []),
            dragonRepository: MockedDragonStateRepository(),
            navigationManager: nil
        ))
    }
}
