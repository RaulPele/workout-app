//
//  ExercisePickerView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExercisePickerView
/// Pick several exercises at once to add to a workout, from the user's own and the built-in ones.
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
                    onToggle: viewModel.canPick(item.definition) ? { viewModel.toggle(item.definition) } : nil
                )
            }
        } onCreate: { name in
            viewModel.handleCreateTapped(name: name)
        }
        .navigationTitle("Add Exercises")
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
            ExerciseEditorScreen(newName: newExercise.name, onSaved: viewModel.handleCreated)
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
                libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedPullUp]),
                catalogRepository: ExerciseCatalogRepository(),
                definitionIdsInWorkout: [ExerciseDefinition.mockedPullUp.id]
            ),
            onAdd: { _ in }
        )
    }
}
