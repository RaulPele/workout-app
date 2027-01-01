//
//  WorkoutTemplateEditorView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - WorkoutTemplateEditorView
/// Create or edit a workout template: name, exercises (reorderable, expandable to edit targets).
/// Goes inside a navigation stack: as its root, or pushed by Suggest a Workout.
struct WorkoutTemplateEditorView: View {

    // MARK: - Properties
    @State private var viewModel: WorkoutTemplateEditorViewModel
    @State private var isConfirmingDiscard = false
    @Environment(\.dismiss) private var dismiss

    /// Back instead of Cancel, and whoever pushed it closes it after saving.
    private let isPushed: Bool
    private let onSaved: (Workout) -> Void

    // MARK: - Initializers
    init(
        viewModel: WorkoutTemplateEditorViewModel,
        isPushed: Bool = false,
        onSaved: @escaping (Workout) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.isPushed = isPushed
        self.onSaved = onSaved
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                TitleTextField(
                    label: "Name",
                    placeholder: "Workout name",
                    text: $viewModel.name,
                    message: viewModel.nameMessage,
                    isError: true,
                    autofocus: viewModel.needsName
                )

                SectionHeaderView(title: "Exercises", subtitle: viewModel.exercisesSubtitle)

                VStack(spacing: 10) {
                    if viewModel.suggestion != nil {
                        SuggestAnotherButton(
                            isOutOfSuggestions: viewModel.isOutOfSuggestions,
                            action: viewModel.handleSuggestAnotherTapped
                        )
                    }

                    if !viewModel.exercises.isEmpty {
                        ReorderableVStack(viewModel.exercises, spacing: 10, onMove: viewModel.move) { draft, isDragging in
                            EditableExerciseCardView(
                                draft: binding(for: draft),
                                position: viewModel.position(of: draft.id),
                                isExpanded: viewModel.expandedExerciseId == draft.id,
                                onToggle: { viewModel.toggleExpanded(draft.id) },
                                onSwap: { viewModel.handleSwapTapped(draft.id) },
                                onRemove: { viewModel.remove(draft.id) }
                            )
                            .scaleEffect(isDragging ? 1.03 : 1)
                            .shadow(color: Color.shadow.opacity(isDragging ? 1 : 0), radius: 12, y: 4)
                        }
                    }

                    DashedActionCard(
                        title: "Add Exercises",
                        cornerRadius: CardStyle.compactCornerRadius,
                        action: viewModel.handleAddExercisesTapped
                    )
                }
                .padding(.top, 8)

                if let footnote = viewModel.footnote {
                    Text(footnote)
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                }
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
            if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: leave)
                }
            } else if viewModel.hasChanges {
                // In place of the system's, which can't ask first.
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back", systemImage: "chevron.backward", action: leave)
                        .tint(.textPrimary)
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button {
                    Task {
                        guard let workout = await viewModel.save() else { return }
                        onSaved(workout)
                        if !isPushed { dismiss() }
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
        .navigationBarBackButtonHidden(isPushed && viewModel.hasChanges)
        .navigationDestination(isPresented: $viewModel.isPickerPresented) {
            ExercisePickerScreen(definitionIdsInWorkout: viewModel.definitionIdsInWorkout) { definitions in
                viewModel.add(definitions)
            }
        }
        .navigationDestination(item: $viewModel.swappedExercise) { draft in
            ExerciseSwapScreen(
                exercise: draft.exercise,
                workoutExercises: viewModel.exercises.map(\.exercise),
                choices: viewModel.suggestion?.choices,
                onSwap: viewModel.swapExercise
            )
        }
        .sheet(isPresented: $viewModel.isCatalogPickerPresented) {
            CatalogExercisePickerSheet { exercise in
                viewModel.add(exercise)
            }
        }
        .confirmationDialog("Discard your changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button("Discard Changes", role: .destructive) {
                dismiss()
            }
        }
        .alert("Replace your changes?", isPresented: $viewModel.isConfirmingReplacement) {
            Button("Cancel", role: .cancel) {}
            Button("Replace", role: .destructive, action: viewModel.suggestAnother)
        } message: {
            Text("You changed this workout. Another suggestion starts over.")
        }
        .alert("Couldn't Save", isPresented: Binding(presenting: $viewModel.errorMessage)) {
            Button("OK") {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .errorFeedback(for: viewModel.errorMessage)
        // A removed exercise.
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.exercises.count) { $1 < $0 }
        .sensoryFeedback(.success, trigger: viewModel.isSaving) { wasSaving, isSaving in
            wasSaving && !isSaving && viewModel.errorMessage == nil
        }
    }

    // MARK: - Private Methods
    private func leave() {
        if viewModel.hasChanges {
            isConfirmingDiscard = true
        } else {
            dismiss()
        }
    }

    // MARK: - Bindings
    private func binding(for draft: ExerciseDraft) -> Binding<ExerciseDraft> {
        Binding(
            get: { viewModel.exercises.first { $0.id == draft.id } ?? draft },
            set: { updated in
                if let index = viewModel.exercises.firstIndex(where: { $0.id == draft.id }) {
                    viewModel.exercises[index] = updated
                }
            }
        )
    }
}

// MARK: - Previews
#Preview("New") {
    NavigationStack {
        WorkoutTemplateEditorView(viewModel: WorkoutTemplateEditorViewModel(workoutRepository: MockedWorkoutRepository()))
    }
}

#Preview("From a freestyle session") {
    NavigationStack {
        WorkoutTemplateEditorView(viewModel: WorkoutTemplateEditorViewModel(
            workoutRepository: MockedWorkoutRepository(),
            source: .sessionPlan(WorkoutSession.mockedFreestyle.workoutTemplate)
        ))
    }
}

#Preview("Edit") {
    NavigationStack {
        WorkoutTemplateEditorView(viewModel: WorkoutTemplateEditorViewModel(
            workoutRepository: MockedWorkoutRepository(),
            source: .saved(.mockedWorkoutTemplate)
        ))
    }
}
