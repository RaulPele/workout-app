//
//  ExercisePickerView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExercisePickerView
/// Pick several exercises at once to add to a workout, or one to swap for, from the user's own and the built-in ones.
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
        ExerciseListScrollView(list: viewModel.list) {
            ExerciseListSectionsView(sections: viewModel.list.sections) { item, _ in
                ExercisePickerRowView(
                    item: item,
                    accessory: viewModel.accessory(for: item.definition),
                    onPick: viewModel.canPick(item.definition) ? { pick(item.definition) } : nil
                )
            }
        } onCreate: { name in
            viewModel.handleCreateTapped(name: name)
        }
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New Exercise", systemImage: "plus", action: viewModel.handleNewExerciseTapped)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !viewModel.selectedDefinitions.isEmpty {
                BottomActionBar(title: viewModel.addButtonTitle) {
                    onAdd(viewModel.selectedDefinitions)
                    dismiss()
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: viewModel.selectedDefinitions.isEmpty)
        .sensoryFeedback(.selection, trigger: viewModel.selectedDefinitions.count)
        .fullScreenCover(item: $viewModel.newExercise) { newExercise in
            ExerciseEditorScreen(newName: newExercise.name, onSaved: handleCreated)
        }
        .task {
            await viewModel.load()
        }
    }

    // MARK: - Private Methods
    private func pick(_ definition: ExerciseDefinition) {
        switch viewModel.purpose {
        case .add: viewModel.toggle(definition)
        case .swap: onAdd([definition])
        }
    }

    private func handleCreated(_ definition: ExerciseDefinition) {
        switch viewModel.purpose {
        case .add: viewModel.handleCreated(definition)
        case .swap: onAdd([definition])
        }
    }
}

// MARK: - Previews
#Preview {
    NavigationStack {
        ExercisePickerView(
            viewModel: ExercisePickerViewModel(
                libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedPullUp]),
                catalogRepository: ExerciseCatalogRepository(),
                preferencesStore: MockedWorkoutPreferencesStore(),
                definitionIdsInWorkout: [ExerciseDefinition.mockedPullUp.id]
            ),
            onAdd: { _ in }
        )
    }
}
