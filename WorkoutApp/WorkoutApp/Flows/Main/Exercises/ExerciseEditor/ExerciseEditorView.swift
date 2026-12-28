//
//  ExerciseEditorView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseEditorView
/// Create or edit a library exercise: name, muscles and equipment.
struct ExerciseEditorView: View {

    // MARK: - Properties
    @State private var viewModel: ExerciseEditorViewModel
    @State private var isConfirmingDiscard = false
    @Environment(\.dismiss) private var dismiss

    private let onSaved: (ExerciseDefinition) -> Void
    private let equipmentOptions: [Equipment?] = [nil] + Equipment.allCases

    // MARK: - Initializers
    init(viewModel: ExerciseEditorViewModel, onSaved: @escaping (ExerciseDefinition) -> Void = { _ in }) {
        self._viewModel = State(initialValue: viewModel)
        self.onSaved = onSaved
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        TitleTextField(
                            label: "Name",
                            placeholder: "Exercise name",
                            text: $viewModel.name,
                            message: viewModel.nameMessage,
                            isError: true,
                            autofocus: !viewModel.isEditing
                        )

                        if let note = viewModel.workoutsNote {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Image(systemName: "dumbbell")
                                    .accessibilityHidden(true)
                                Text(note)
                            }
                            .appFont(.caption)
                            .foregroundStyle(.textSecondary)
                        }
                    }

                    ChipSelectionSectionView(
                        title: "Muscles",
                        subtitle: "The main muscles it works",
                        options: MuscleGroup.allCases,
                        label: \.displayName,
                        isSelected: { viewModel.muscles.contains($0) },
                        onToggle: { viewModel.toggleMuscle($0) }
                    )

                    ChipSelectionSectionView(
                        title: "Equipment",
                        subtitle: "Pick one",
                        options: equipmentOptions,
                        label: { $0?.displayName ?? "None" },
                        isSelected: { viewModel.equipment == $0 },
                        onToggle: { viewModel.equipment = $0 }
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.appBackground)
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if viewModel.hasChanges {
                            isConfirmingDiscard = true
                        } else {
                            dismiss()
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            if let definition = await viewModel.save() {
                                onSaved(definition)
                                dismiss()
                            }
                        }
                    } label: {
                        // Dark ink on the accent fill: white on orange is too low-contrast.
                        Text("Save")
                            .bold()
                            .foregroundStyle(viewModel.canSave ? Color.textOnAccent : Color.textDisabled)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.accent)
                    .disabled(!viewModel.canSave)
                }
            }
            .confirmationDialog("Discard your changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                Button("Discard Changes", role: .destructive) {
                    dismiss()
                }
            }
            .alert("Couldn't Save", isPresented: Binding(presenting: $viewModel.errorMessage)) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .errorFeedback(for: viewModel.errorMessage)
            .sensoryFeedback(.success, trigger: viewModel.isSaving) { wasSaving, isSaving in
                wasSaving && !isSaving && viewModel.errorMessage == nil
            }
            .task {
                await viewModel.load()
            }
        }
    }
}

// MARK: - Previews
#Preview("New") {
    ExerciseEditorView(viewModel: ExerciseEditorViewModel(
        libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedBBSquats]),
        workoutRepository: MockedWorkoutRepository()
    ))
}

#Preview("Edit") {
    ExerciseEditorView(viewModel: ExerciseEditorViewModel(
        libraryRepository: MockedUserExerciseLibraryRepository(seed: [.mockedBBBenchPress]),
        workoutRepository: MockedWorkoutRepository(),
        definition: .mockedBBBenchPress
    ))
}
