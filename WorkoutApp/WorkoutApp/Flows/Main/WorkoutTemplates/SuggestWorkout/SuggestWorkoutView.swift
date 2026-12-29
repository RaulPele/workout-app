//
//  SuggestWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - SuggestWorkoutView
/// Suggest a Workout: what to train, how long and with what, all chosen already. The first time it asks for
/// the equipment before anything else. The suggestion opens in the workout editor.
struct SuggestWorkoutView: View {

    // MARK: - Properties
    @State private var viewModel: SuggestWorkoutViewModel
    @Environment(\.dismiss) private var dismiss

    private let onSaved: (Workout) -> Void

    // MARK: - Initializers
    init(viewModel: SuggestWorkoutViewModel, onSaved: @escaping (Workout) -> Void) {
        self._viewModel = State(initialValue: viewModel)
        self.onSaved = onSaved
    }

    // MARK: - Body
    var body: some View {
        NavigationStack(path: $viewModel.path) {
            Group {
                if viewModel.isAskingForEquipment {
                    FirstEquipmentView(viewModel: viewModel)
                } else {
                    WorkoutChoicesView(viewModel: viewModel)
                }
            }
            .transition(.opacity)
            .animation(.snappy, value: viewModel.isAskingForEquipment)
            .background(Color.appBackground)
            .navigationTitle("Suggest a Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .navigationDestination(for: SuggestWorkoutRoute.self) { route in
                switch route {
                case .equipment:
                    YourEquipmentView(viewModel: viewModel)
                case .muscles:
                    ChooseMusclesView(viewModel: viewModel)
                case .avoid:
                    AvoidView(viewModel: viewModel)
                case .result:
                    if let editor = viewModel.resultEditor {
                        WorkoutTemplateEditorView(viewModel: editor, isPushed: true, onSaved: onSaved)
                    }
                }
            }
        }
        .alert("Something Went Wrong", isPresented: Binding(presenting: $viewModel.errorMessage)) {
            Button("OK") {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .errorFeedback(for: viewModel.errorMessage)
        .task {
            await viewModel.load()
        }
    }
}

// MARK: - Previews
#Preview("First time") {
    SuggestWorkoutView(
        viewModel: SuggestWorkoutViewModel(
            workoutRepository: MockedWorkoutRepository(),
            catalogRepository: ExerciseCatalogRepository(),
            preferencesStore: MockedWorkoutPreferencesStore()
        ),
        onSaved: { _ in }
    )
}

#Preview("Choices") {
    SuggestWorkoutView(
        viewModel: SuggestWorkoutViewModel(
            workoutRepository: MockedWorkoutRepository(),
            catalogRepository: ExerciseCatalogRepository(),
            preferencesStore: MockedWorkoutPreferencesStore(
                preferences: WorkoutPreferences(equipment: AvailableEquipment())
            )
        ),
        onSaved: { _ in }
    )
}
