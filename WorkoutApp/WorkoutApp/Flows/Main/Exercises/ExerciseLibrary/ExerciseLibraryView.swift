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
    @Bindable var viewModel: ExerciseLibraryViewModel

    // MARK: - Body
    var body: some View {
        ExerciseListScrollView(list: viewModel.list, onRefresh: viewModel.load) {
            if viewModel.showsRecentlyTrained {
                RecentlyTrainedSectionView(
                    exercises: viewModel.recentlyTrained,
                    onOpen: viewModel.handleExerciseTapped,
                    onEdit: viewModel.handleEditTapped,
                    onDelete: viewModel.handleDeleteTapped
                )
                .padding(.bottom, 18)
            }

            ExerciseListSectionsView(
                sections: viewModel.list.sections,
                onSeeAll: viewModel.handleSeeAllTapped
            ) { item, section in
                ExerciseLibraryRowButton(
                    item: item,
                    listedMuscle: section.muscle,
                    onOpen: { viewModel.handleExerciseTapped(item.definition) },
                    onEdit: { viewModel.handleEditTapped(item.definition) },
                    onDelete: { viewModel.handleDeleteTapped(item.definition) }
                )
            }
        } header: {
            ExerciseLibraryHeaderView(onNewExercise: viewModel.handleNewExerciseTapped)
                .padding(.horizontal, 20)
        } onCreate: { name in
            viewModel.handleCreateTapped(name: name)
        }
        .animation(.snappy, value: viewModel.recentlyTrained)
        // The header replaces the bar; the title still names this screen in the back menu.
        .navigationTitle("Exercises")
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $viewModel.activeEditor) { editor in
            ExerciseEditorScreen(definition: editor.definition, newName: editor.newName)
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
            catalogRepository: ExerciseCatalogRepository(),
            preferencesStore: MockedWorkoutPreferencesStore(),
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
            catalogRepository: ExerciseCatalogRepository(),
            preferencesStore: MockedWorkoutPreferencesStore(),
            statsService: container.workoutStatsService,
            navigationManager: ExercisesNavigationManager()
        ))
    }
    .environment(\.dependencyContainer, container)
}

#Preview("None of your own") {
    let container = MockedDependencyContainer(sessions: [])
    NavigationStack {
        ExerciseLibraryView(viewModel: ExerciseLibraryViewModel(
            libraryRepository: MockedUserExerciseLibraryRepository(),
            catalogRepository: ExerciseCatalogRepository(),
            preferencesStore: MockedWorkoutPreferencesStore(),
            statsService: container.workoutStatsService,
            navigationManager: ExercisesNavigationManager()
        ))
    }
    .environment(\.dependencyContainer, container)
}
