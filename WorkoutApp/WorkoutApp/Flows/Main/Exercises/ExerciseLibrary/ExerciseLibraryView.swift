//
//  ExerciseLibraryView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseLibraryView
/// The Exercises tab: your exercise library, grouped by muscle, under a custom header in place of
/// the navigation bar, with search and a muscle filter.
struct ExerciseLibraryView: View {

    // MARK: - Properties
    @State private var viewModel: ExerciseLibraryViewModel

    // MARK: - Initializers
    init(viewModel: ExerciseLibraryViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        RefreshableScrollView(onRefresh: viewModel.load) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 14) {
                    ExerciseLibraryHeaderView(onNewExercise: viewModel.handleNewExerciseTapped)

                    if viewModel.showsSearch {
                        SearchField(prompt: "Search exercises", text: $viewModel.searchText)
                    }
                }
                .padding(.horizontal, 20)

                if viewModel.availableMuscles.count > 1 {
                    MuscleFilterBarView(muscles: viewModel.availableMuscles, selection: $viewModel.selectedMuscle)
                }

                LazyVStack(alignment: .leading, spacing: 18) {
                    if viewModel.showsRecentlyTrained {
                        RecentlyTrainedSectionView(
                            exercises: viewModel.recentlyTrained,
                            onOpen: viewModel.handleExerciseTapped,
                            onEdit: viewModel.handleEditTapped,
                            onDelete: viewModel.handleDeleteTapped
                        )
                    }

                    ForEach(viewModel.sections) { section in
                        ExerciseLibrarySectionView(
                            section: section,
                            onOpen: viewModel.handleExerciseTapped,
                            onEdit: viewModel.handleEditTapped,
                            onDelete: viewModel.handleDeleteTapped
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)

                if viewModel.showsNoResults {
                    EmptyStateView(
                        title: viewModel.noResultsTitle,
                        message: "Check the spelling or try another muscle.",
                        systemImage: "magnifyingglass"
                    )
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Color.appBackground)
        .overlay {
            if viewModel.isLibraryEmpty {
                EmptyStateView(
                    title: "Add your first exercise",
                    message: "Exercises are the building blocks of your workouts.",
                    systemImage: "figure.strengthtraining.traditional",
                    actionTitle: "New Exercise",
                    action: viewModel.handleNewExerciseTapped
                )
            }
        }
        .animation(.snappy, value: viewModel.selectedMuscle)
        .animation(.snappy, value: viewModel.recentlyTrained)
        // The header replaces the bar; the title still names this screen in the back menu.
        .navigationTitle("Exercises")
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $viewModel.activeEditor) { editor in
            ExerciseEditorScreen(definition: editor.definition)
        }
        .confirmationDialog(
            "Delete \(viewModel.pendingDeletion?.name ?? "exercise")?",
            isPresented: Binding(presenting: $viewModel.pendingDeletion),
            titleVisibility: .visible
        ) {
            Button("Delete Exercise", role: .destructive, action: viewModel.confirmDeletion)
        } message: {
            Text("Workouts that use it keep their copy.")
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
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview("Sample history") {
    // The sample exercises in the library, with 12 weeks of sessions.
    let container = MockedDependencyContainer()
    NavigationStack {
        ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(
            libraryRepository: MockedUserExerciseLibraryRepository(seed: SampleHistory.exerciseDefinitions),
            statsService: container.workoutStatsService,
            navigationManager: ExercisesNavigationManager()
        ))
        .exerciseDetailDestination()
    }
    .environment(\.dependencyContainer, container)
}

#Preview("No sessions") {
    let container = MockedDependencyContainer(sessions: [])
    NavigationStack {
        ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(
            libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedBBBenchPress, .mockedBBSquats, .mockedPullUp]),
            statsService: container.workoutStatsService,
            navigationManager: ExercisesNavigationManager()
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("Empty") {
    let container = MockedDependencyContainer(sessions: [])
    NavigationStack {
        ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(
            libraryRepository: MockedUserExerciseLibraryRepository(),
            statsService: container.workoutStatsService,
            navigationManager: ExercisesNavigationManager()
        ))
    }
    .environment(\.dependencyContainer, container)
}
