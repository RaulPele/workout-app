//
//  HomeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeView
/// The Home tab: the date and a greeting with the Account button, then the streak, "This week" and the workout
/// to do next.
/// With no sessions yet the dragon's egg waits here, with what it takes to hatch him.
struct HomeView: View {

    // MARK: - Properties
    @Bindable var viewModel: HomeViewModel

    @Environment(\.scenePhase) private var scenePhase
    /// The scroll view's visible height, so empty states can sit in the middle of the screen.
    @State private var viewportHeight: CGFloat = 0

    /// `nil` while a workout is running.
    private var startFreestyle: (() -> Void)? {
        guard viewModel.canStart else { return nil }
        return { viewModel.handleStartFreestyleTapped() }
    }

    // MARK: - Body
    var body: some View {
        RefreshableScrollView(onRefresh: viewModel.reload) {
            VStack(alignment: .leading, spacing: 14) {
                HomeHeaderView(dateLine: viewModel.dateLine, greeting: viewModel.greeting)
                    // The room the egg jumps in reaches up here, and would take the Account button's taps.
                    .zIndex(1)

                switch viewModel.content {
                case .loading:
                    ProgressView()
                        .tint(.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: viewportHeight * 0.7)

                case .loadError(let message):
                    EmptyStateView(
                        title: "Couldn't load your week",
                        message: message,
                        systemImage: "exclamationmark.triangle",
                        actionTitle: "Try Again",
                        action: { Task { await viewModel.reload() } }
                    )
                    .frame(minHeight: viewportHeight * 0.7)

                case .noWorkouts:
                    HomeFirstWorkoutView(
                        step: .create,
                        onAction: viewModel.handleCreateWorkoutTapped,
                        onStartFreestyle: startFreestyle
                    )
                    .frame(minHeight: viewportHeight * 0.7)

                case .noSessions(let upNext):
                    HomeFirstWorkoutView(
                        step: .start(workoutName: viewModel.canStart ? upNext?.name : nil),
                        onAction: viewModel.handleStartTapped,
                        onStartFreestyle: startFreestyle
                    )
                    .frame(minHeight: viewportHeight * 0.7)

                case .week(let summary, let streak, let dragon, let upNext, let offersNewWorkout):
                    HomeStreakCardView(summary: streak, dragon: dragon, onOpen: viewModel.handleDragonTapped)

                    HomeWeekCardView(summary: summary)

                    if viewModel.canStart {
                        HomeUpNextCardView(
                            workout: upNext,
                            onStart: viewModel.handleStartTapped,
                            onStartFreestyle: viewModel.handleStartFreestyleTapped
                        )
                    }

                    if offersNewWorkout {
                        HomeNewWorkoutPromptView(onCreate: viewModel.handleCreateWorkoutTapped)
                    }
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
        .animation(.snappy, value: viewModel.content)
        .animation(.snappy, value: viewModel.canStart)
        // The header replaces the bar; the title still names this screen in the back menu.
        .navigationTitle("Home")
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $viewModel.isCreatingWorkout) {
            WorkoutTemplateEditorScreen()
        }
        .holdsWorkoutComplete(while: viewModel.isCreatingWorkout)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.refreshNow()
            }
        }
        .task {
            await viewModel.load()
            await viewModel.keepCurrent()
        }
    }
}

// MARK: - Previews
private struct HomePreview: View {
    let container: MockedDependencyContainer

    var body: some View {
        NavigationStack {
            HomeView(viewModel: HomeViewModel(
                statsService: container.workoutStatsService,
                workoutRepository: container.workoutTemplateRepository,
                dragonRepository: container.dragonStateRepository,
                phoneWorkout: PhoneWorkoutPresenter(workout: container.liveWorkout, watch: container.watchWorkout, watchStarter: container.watchWorkoutStarter, statsService: container.workoutStatsService),
                navigationManager: nil
            ))
        }
        .environment(\.dependencyContainer, container)
    }
}

#Preview("This week") {
    HomePreview(container: MockedDependencyContainer())
}

#Preview("Nothing this week") {
    let lastWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: .now) ?? .now
    HomePreview(container: MockedDependencyContainer(sessions: SampleHistory(weeks: 4, now: lastWeek).sessions))
}

#Preview("No workouts, with history") {
    HomePreview(container: MockedDependencyContainer(templates: []))
}

#Preview("No sessions yet") {
    HomePreview(container: MockedDependencyContainer(sessions: []))
}

#Preview("Empty") {
    HomePreview(container: MockedDependencyContainer(sessions: [], templates: []))
}
