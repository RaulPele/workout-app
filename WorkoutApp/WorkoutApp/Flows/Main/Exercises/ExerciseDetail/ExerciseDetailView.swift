//
//  ExerciseDetailView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseDetailView
/// One exercise's progress: its name and tags, its best numbers, its est. 1RM over the last
/// 12 weeks and its recent sessions with PRs. Edit opens the exercise editor.
/// Push it with `ExerciseDetailRoute`; see `exerciseDetailDestination()`.
struct ExerciseDetailView: View {

    // MARK: - Properties
    @State private var viewModel: ExerciseDetailViewModel

    // MARK: - Initializers
    init(viewModel: ExerciseDetailViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ExerciseDetailHeaderView(name: viewModel.title, tags: viewModel.tags)

                if !viewModel.hasLoaded {
                    ProgressView()
                        .tint(.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                } else if viewModel.history == nil {
                    ExerciseDetailTilesView(stats: viewModel.tiles)

                    EmptyStateView(
                        title: "No sessions yet",
                        message: "Do it in a workout and its progress shows up here.",
                        systemImage: "chart.line.uptrend.xyaxis"
                    )
                } else {
                    ExerciseDetailTilesView(stats: viewModel.tiles)

                    ExerciseProgressChartCardView(
                        chart: viewModel.chart,
                        subtitle: viewModel.chartSubtitle,
                        message: viewModel.chartMessage
                    )

                    ExerciseRecentSessionsCardView(rows: viewModel.recentSessions, valueTitle: viewModel.recentValueTitle)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .background(Color.appBackground)
        // The header shows the name, so the bar doesn't; the title still names this screen in
        // the back menu.
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar {
            if viewModel.isInLibrary {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit", action: viewModel.handleEditTapped)
                }
            }
        }
        .fullScreenCover(isPresented: $viewModel.isEditorPresented) {
            ExerciseEditorScreen(definition: viewModel.definition, onSaved: viewModel.handleSaved)
        }
        .errorFeedback(for: viewModel.errorMessage)
        .alert("Something Went Wrong", isPresented: Binding(presenting: $viewModel.errorMessage)) {
            Button("OK") {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .holdsWorkoutComplete(while: viewModel.isEditorPresented || viewModel.errorMessage != nil)
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview("Trained") {
    NavigationStack {
        ExerciseDetailView(viewModel: ExerciseDetailViewModel(
            definition: SampleExerciseCatalog.squat,
            statsService: MockedWorkoutStatsService(),
            libraryRepository: MockedUserExerciseLibraryRepository(seed: SampleHistory.exerciseDefinitions)
        ))
    }
}

#Preview("Bodyweight") {
    NavigationStack {
        ExerciseDetailView(viewModel: ExerciseDetailViewModel(
            definition: SampleExerciseCatalog.pullups,
            statsService: MockedWorkoutStatsService(),
            libraryRepository: MockedUserExerciseLibraryRepository(seed: SampleHistory.exerciseDefinitions)
        ))
    }
}

#Preview("Never trained") {
    NavigationStack {
        ExerciseDetailView(viewModel: ExerciseDetailViewModel(
            definition: .mockedBBBenchPress,
            statsService: MockedWorkoutStatsService(),
            libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedBBBenchPress])
        ))
    }
}

#Preview("Not in the last 12 weeks") {
    let monthsAgo = Calendar.current.date(byAdding: .weekOfYear, value: -20, to: .now) ?? .now
    NavigationStack {
        ExerciseDetailView(viewModel: ExerciseDetailViewModel(
            definition: SampleExerciseCatalog.benchPress,
            statsService: MockedWorkoutStatsService(sessions: SampleHistory(weeks: 8, now: monthsAgo).sessions),
            libraryRepository: MockedUserExerciseLibraryRepository(seed: SampleHistory.exerciseDefinitions)
        ))
    }
}
