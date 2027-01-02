//
//  WorkoutTemplateDetailView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WorkoutTemplateDetailView
/// A read-only overview of a workout template, with Start, Edit, Duplicate and Delete.
struct WorkoutTemplateDetailView: View {

    // MARK: - Properties
    @Bindable var viewModel: WorkoutTemplateDetailViewModel

    // MARK: - Body
    var body: some View {
        Group {
            if let workout = viewModel.workout {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        WorkoutTemplateDetailHeaderView(workout: workout)

                        if let volume = viewModel.volume {
                            TemplateVolumeCardView(summary: volume)
                                .padding(.top, 14)
                        }

                        SectionHeaderView(title: "Exercises")

                        VStack(spacing: 10) {
                            ForEach(workout.exercises.enumerated(), id: \.element.id) { index, exercise in
                                TemplateExerciseCardView(
                                    position: index + 1,
                                    exercise: exercise,
                                    lastSet: viewModel.lastSet(for: exercise)
                                )
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
                .safeAreaInset(edge: .bottom) {
                    if viewModel.canStart {
                        StartWorkoutView(runsOnWatch: viewModel.runsOnWatch, onStart: viewModel.handleStartTapped)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                            .padding(.bottom, 12)
                            .bottomFadeBackground()
                    }
                }
                // The header shows the name, so the bar doesn't; the title still names this
                // screen in the back menu.
                .navigationTitle(workout.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(removing: .title)
            } else if viewModel.hasLoaded {
                EmptyStateView(
                    title: "Workout not found",
                    message: "It may have been deleted.",
                    systemImage: "questionmark.folder"
                )
            }
        }
        .background(Color.appBackground)
        .toolbar {
            if viewModel.workout != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit", action: viewModel.handleEditTapped)
                }

                ToolbarItem(placement: .primaryAction) {
                    Menu("More", systemImage: "ellipsis") {
                        Button("Duplicate", systemImage: "plus.square.on.square", action: viewModel.handleDuplicateTapped)
                        Button("Delete", systemImage: "trash", role: .destructive, action: viewModel.handleDeleteTapped)
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $viewModel.isEditorPresented) {
            WorkoutTemplateEditorScreen(workout: viewModel.workout)
        }
        .confirmationDialog(
            "Delete \(viewModel.workout?.name ?? "workout")?",
            isPresented: $viewModel.isConfirmingDeletion,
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
            while: viewModel.isEditorPresented || viewModel.isConfirmingDeletion || viewModel.errorMessage != nil
        )
    }
}

// MARK: - Previews
#Preview("Sample history") {
    // Pull Day: weighted lifts and a bodyweight exercise (Pullups).
    let container = MockedDependencyContainer()
    let pullDay = SampleHistory.preview.templates[1]
    NavigationStack {
        WorkoutTemplateDetailView(viewModel: WorkoutTemplateDetailViewModel(
            workoutId: pullDay.id,
            workoutRepository: container.workoutTemplateRepository,
            statsService: container.workoutStatsService,
            phoneWorkout: PhoneWorkoutPresenter(workout: container.liveWorkout, watch: container.watchWorkout, watchStarter: container.watchWorkoutStarter, statsService: container.workoutStatsService),
            navigationManager: WorkoutTemplatesNavigationManager()
        ))
        .task { try? await container.workoutTemplateRepository.loadData() }
    }
    .environment(\.dependencyContainer, container)
}

#Preview("Never done") {
    let container = MockedDependencyContainer(sessions: [], templates: [.mockedWorkoutTemplate])
    NavigationStack {
        WorkoutTemplateDetailView(viewModel: WorkoutTemplateDetailViewModel(
            workoutId: Workout.mockedWorkoutTemplate.id,
            workoutRepository: container.workoutTemplateRepository,
            statsService: container.workoutStatsService,
            phoneWorkout: PhoneWorkoutPresenter(workout: container.liveWorkout, watch: container.watchWorkout, watchStarter: container.watchWorkoutStarter, statsService: container.workoutStatsService),
            navigationManager: WorkoutTemplatesNavigationManager()
        ))
        .task { try? await container.workoutTemplateRepository.loadData() }
    }
    .environment(\.dependencyContainer, container)
}
