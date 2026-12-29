//
//  ExerciseSwapView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseSwapView
/// Swap Exercise: the good matches for one exercise of a workout, or any other from the whole list.
struct ExerciseSwapView: View {

    // MARK: - Properties
    @State private var viewModel: ExerciseSwapViewModel

    private let onSwap: (ExerciseDefinition) -> Void

    // MARK: - Initializers
    init(viewModel: ExerciseSwapViewModel, onSwap: @escaping (ExerciseDefinition) -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onSwap = onSwap
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    ExerciseListSectionHeaderView(title: "Instead of")
                    SwappedExerciseCardView(exercise: viewModel.exercise)
                }

                if viewModel.hasLoaded {
                    VStack(alignment: .leading, spacing: 8) {
                        ExerciseListSectionHeaderView(
                            title: "Good matches",
                            subtitle: viewModel.matches.isEmpty ? nil : viewModel.matchesSubtitle
                        )

                        if viewModel.matches.isEmpty {
                            Text("Nothing else for the same muscles fits your equipment and what you avoid.")
                                .appFont(.body)
                                .foregroundStyle(.textSecondary)
                        } else {
                            ExerciseSwapMatchesView(
                                matches: viewModel.matches,
                                shownMatches: viewModel.shownMatches,
                                onSwap: onSwap,
                                onSeeAll: viewModel.handleSeeAllTapped
                            )
                        }
                    }

                    ValueRowView(
                        title: "All Exercises",
                        value: viewModel.exerciseCount?.formatted() ?? ""
                    ) {
                        viewModel.isShowingAll = true
                    }
                    .cardStyle(cornerRadius: CardStyle.compactCornerRadius, padding: EdgeInsets())

                    Text("Sets, reps and rest stay the same.")
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground)
        .navigationTitle("Swap Exercise")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $viewModel.isShowingAll) {
            ExercisePickerScreen(
                purpose: .swap,
                definitionIdsInWorkout: viewModel.definitionIdsInWorkout,
                allowsRepeats: false
            ) { definitions in
                definitions.first.map(onSwap)
            }
        }
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        ExerciseSwapView(
            viewModel: ExerciseSwapViewModel(
                exercise: .mockedBBBenchPress,
                workoutExercises: [.mockedBBBenchPress, .mockedBBSquats],
                choices: WorkoutChoices(),
                libraryRepository: MockedUserExerciseLibraryRepository(),
                catalogRepository: ExerciseCatalogRepository(),
                preferencesStore: MockedWorkoutPreferencesStore()
            ),
            onSwap: { _ in }
        )
    }
}
