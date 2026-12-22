//
//  HomeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeView
/// The Home tab: the date and a greeting with the Account button, then the streak and "This week".
/// With no sessions yet it points to the Watch, or offers a first workout when there are none.
struct HomeView: View {

    // MARK: - Properties
    @Bindable var viewModel: HomeViewModel

    @Environment(\.scenePhase) private var scenePhase
    /// The scroll view's visible height, so empty states can sit in the middle of the screen.
    @State private var viewportHeight: CGFloat = 0

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HomeHeaderView(dateLine: viewModel.dateLine, greeting: viewModel.greeting)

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
                    EmptyStateView(
                        title: "Build your first workout",
                        message: "Pick exercises, set your sets and reps, and it syncs to your Apple Watch.",
                        systemImage: "dumbbell",
                        actionTitle: "Create a Workout",
                        action: viewModel.handleCreateWorkoutTapped
                    )
                    .frame(minHeight: viewportHeight * 0.7)

                case .noSessions:
                    EmptyStateView(
                        title: "Start on your Apple Watch",
                        message: "Your workouts are on your Watch. Pick one there, and your week shows up here when you finish.",
                        systemImage: "applewatch"
                    )
                    .frame(minHeight: viewportHeight * 0.7)

                case .week(let summary, let streak, let offersNewWorkout):
                    HomeStreakCardView(summary: streak)

                    HomeWeekCardView(summary: summary, pointsToWatch: !offersNewWorkout)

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
        // The header replaces the bar; the title still names this screen in the back menu.
        .navigationTitle("Home")
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            await viewModel.reload()
        }
        .fullScreenCover(isPresented: $viewModel.isCreatingWorkout) {
            WorkoutTemplateEditorScreen()
        }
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
#Preview("This week") {
    let container = MockedDependencyContainer()
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            statsService: container.workoutStatsService,
            workoutRepository: container.workoutTemplateRepository
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("Nothing this week") {
    let lastWeek = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: .now) ?? .now
    let container = MockedDependencyContainer(sessions: SampleHistory(weeks: 4, now: lastWeek).sessions)
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            statsService: container.workoutStatsService,
            workoutRepository: container.workoutTemplateRepository
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("No workouts, with history") {
    let container = MockedDependencyContainer(templates: [])
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            statsService: container.workoutStatsService,
            workoutRepository: container.workoutTemplateRepository
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("No sessions yet") {
    let container = MockedDependencyContainer(sessions: [])
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            statsService: container.workoutStatsService,
            workoutRepository: container.workoutTemplateRepository
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("Empty") {
    let container = MockedDependencyContainer(sessions: [], templates: [])
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            statsService: container.workoutStatsService,
            workoutRepository: container.workoutTemplateRepository
        ))
    }
    .environment(\.dependencyContainer, container)
}
