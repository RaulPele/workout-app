//
//  WorkoutTemplatesListView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.05.2023.
//

import SwiftUI

struct WorkoutTemplatesList {

    /// The Workouts tab: your workout templates as cards, under a custom header in place of the
    /// navigation bar.
    struct ContentView: View {

        // MARK: - Properties
        @Bindable var viewModel: ViewModel
        let transitionNamespace: Namespace.ID

        @Environment(\.scenePhase) private var scenePhase

        /// `nil` while a workout is running.
        private var startFreestyle: (() -> Void)? {
            guard viewModel.canStart else { return nil }
            return { viewModel.handleStartFreestyleTapped() }
        }

        // MARK: - Body
        var body: some View {
            RefreshableScrollView(onRefresh: viewModel.load) {
                VStack(alignment: .leading, spacing: 18) {
                    WorkoutTemplatesListHeaderView(
                        subtitle: viewModel.watchSubtitle,
                        onNewWorkout: viewModel.handleAddButtonTapped
                    )

                    LazyVStack(spacing: 10) {
                        if let startFreestyle, !viewModel.workouts.isEmpty {
                            StartFreestyleCardView(onStart: startFreestyle)
                        }

                        ForEach(viewModel.workouts) { workout in
                            Button {
                                viewModel.handleTemplateTapped(workout)
                            } label: {
                                WorkoutTemplateCardView(workout: workout, lastDone: viewModel.lastDoneLabels[workout.id])
                            }
                            .buttonStyle(.plain)
                            .matchedTransitionSource(id: workout.id, in: transitionNamespace)
                            .contextMenu {
                                Button("Edit", systemImage: "pencil") { viewModel.handleEditTapped(workout) }
                                Button("Duplicate", systemImage: "plus.square.on.square") { viewModel.handleDuplicateTapped(workout) }
                                Button("Delete", systemImage: "trash", role: .destructive) { viewModel.handleDeleteTapped(workout) }
                            }
                            .accessibilityAction(named: "Edit") { viewModel.handleEditTapped(workout) }
                            .accessibilityAction(named: "Duplicate") { viewModel.handleDuplicateTapped(workout) }
                            .accessibilityAction(named: "Delete") { viewModel.handleDeleteTapped(workout) }
                        }

                        if !viewModel.workouts.isEmpty {
                            DashedActionCard(title: "Create a Workout", action: viewModel.handleAddButtonTapped)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .background(Color.appBackground)
            .overlay {
                if viewModel.isEmpty {
                    EmptyStateView(
                        title: "Build your first workout",
                        message: "Pick exercises, sets and reps, then start it here or on your Apple Watch.",
                        systemImage: "dumbbell",
                        actionTitle: "New Workout",
                        action: viewModel.handleAddButtonTapped,
                        secondaryActionTitle: "Start Freestyle",
                        secondaryAction: startFreestyle
                    )
                } else if !viewModel.hasLoaded {
                    ProgressView()
                }
            }
            // The header replaces the bar; the title still names this screen in the back menu.
            .navigationTitle("Workouts")
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $viewModel.activeEditor) { editor in
                WorkoutTemplateEditorScreen(workout: editor.workout)
            }
            .confirmationDialog(
                "Delete \(viewModel.pendingDeletion?.name ?? "workout")?",
                isPresented: Binding(presenting: $viewModel.pendingDeletion),
                titleVisibility: .visible
            ) {
                Button("Delete Workout", role: .destructive, action: viewModel.confirmDeletion)
            } message: {
                Text("It's also removed from your Apple Watch. Past sessions stay in History.")
            }
            .deletionFeedback(for: viewModel.deletionCount)
            .errorFeedback(for: viewModel.errorMessage)
            .alert("Something Went Wrong", isPresented: Binding(presenting: $viewModel.errorMessage)) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .holdsWorkoutComplete(
                while: viewModel.activeEditor != nil || viewModel.pendingDeletion != nil || viewModel.errorMessage != nil
            )
            // "Today" moves on when the app comes back the next day.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    viewModel.refreshNow()
                }
            }
            .task {
                await viewModel.load()
            }
        }
    }
}

// MARK: - Previews
#Preview("Sample history") {
    @Previewable @Namespace var namespace
    // The sample Push, Pull and Leg Day have sessions; the extra workout was never done.
    let container = MockedDependencyContainer(
        templates: SampleHistory.preview.templates + [.mockedWorkoutTemplate]
    )

    NavigationStack {
        WorkoutTemplatesList.ContentView(
            viewModel: .init(
                workoutTemplateRepository: container.workoutTemplateRepository,
                statsService: container.workoutStatsService,
                phoneWorkout: PhoneWorkoutPresenter(workout: container.liveWorkout, watch: container.watchWorkout, watchStarter: container.watchWorkoutStarter, statsService: container.workoutStatsService),
                navigationManager: WorkoutTemplatesNavigationManager()
            ),
            transitionNamespace: namespace
        )
    }
    .environment(\.dependencyContainer, container)
}

#Preview("No sessions yet") {
    @Previewable @Namespace var namespace
    let container = MockedDependencyContainer(sessions: [])

    NavigationStack {
        WorkoutTemplatesList.ContentView(
            viewModel: .init(
                workoutTemplateRepository: container.workoutTemplateRepository,
                statsService: container.workoutStatsService,
                phoneWorkout: PhoneWorkoutPresenter(workout: container.liveWorkout, watch: container.watchWorkout, watchStarter: container.watchWorkoutStarter, statsService: container.workoutStatsService),
                navigationManager: WorkoutTemplatesNavigationManager()
            ),
            transitionNamespace: namespace
        )
    }
    .environment(\.dependencyContainer, container)
}
