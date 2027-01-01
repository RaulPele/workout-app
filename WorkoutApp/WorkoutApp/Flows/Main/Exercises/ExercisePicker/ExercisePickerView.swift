//
//  ExercisePickerView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExercisePickerView
/// Pick several library exercises at once to add to a workout.
/// Pushed inside the workout editor: Back leaves without adding, the bottom bar adds the selection.
struct ExercisePickerView: View {

    // MARK: - Properties
    @State private var viewModel: ExercisePickerViewModel
    @Environment(\.dismiss) private var dismiss

    private let onAdd: ([ExerciseDefinition]) -> Void

    // MARK: - Initializers
    init(viewModel: ExercisePickerViewModel, onAdd: @escaping ([ExerciseDefinition]) -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onAdd = onAdd
    }

    // MARK: - Body
    var body: some View {
        Group {
            if viewModel.isLibraryEmpty {
                EmptyStateView(
                    title: "Your library is empty",
                    message: "Create an exercise to add it to this workout.",
                    systemImage: "figure.strengthtraining.traditional",
                    actionTitle: "New Exercise",
                    action: { viewModel.isCreatingExercise = true }
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        SearchField(prompt: "Search exercises", text: $viewModel.searchText)
                            .padding(.horizontal, 20)

                        if viewModel.availableMuscles.count > 1 {
                            MuscleFilterBarView(muscles: viewModel.availableMuscles, selection: $viewModel.selectedMuscle)
                        }

                        VStack(spacing: 14) {
                            DashedActionCard(title: "New Exercise", cornerRadius: CardStyle.compactCornerRadius) {
                                viewModel.isCreatingExercise = true
                            }

                            if !viewModel.filteredDefinitions.isEmpty {
                                RowsCardView(items: viewModel.filteredDefinitions) { definition in
                                    let row = ExerciseRowView(
                                        definition: definition,
                                        accessory: viewModel.accessory(for: definition),
                                        minHeight: 60
                                    )
                                    if viewModel.canPick(definition) {
                                        Button {
                                            viewModel.toggle(definition)
                                        } label: {
                                            row
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.pickerRow)
                                    } else {
                                        row
                                    }
                                }
                            } else if viewModel.showsNoResults {
                                EmptyStateView(
                                    title: viewModel.noResultsTitle,
                                    message: "Check the spelling or try another muscle.",
                                    systemImage: "magnifyingglass"
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
                .scrollDismissesKeyboard(.immediately)
            }
        }
        .background(Color.appBackground)
        .navigationTitle("Add Exercises")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if !viewModel.selectedIds.isEmpty {
                BottomActionBar(title: viewModel.addButtonTitle) {
                    onAdd(viewModel.selectedDefinitions)
                    dismiss()
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: viewModel.selectedIds.isEmpty)
        .sensoryFeedback(.selection, trigger: viewModel.selectedIds)
        .fullScreenCover(isPresented: $viewModel.isCreatingExercise) {
            ExerciseEditorScreen(onSaved: viewModel.handleCreated)
        }
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        ExercisePickerView(
            viewModel: ExercisePickerViewModel(
                libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedBBBenchPress, .mockedBBSquats, .mockedPullUp]),
                definitionIdsInWorkout: [ExerciseDefinition.mockedBBSquats.id]
            ),
            onAdd: { _ in }
        )
    }
}
