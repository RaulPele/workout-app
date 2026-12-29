//
//  ExercisePickerRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExercisePickerRowView
/// A row of the exercise picker, which picks its exercise.
struct ExercisePickerRowView: View {

    // MARK: - Properties
    let item: ExerciseListItem
    let accessory: ExerciseRowView.Accessory
    /// `nil` when it can't be picked.
    let onToggle: (() -> Void)?

    // MARK: - Body
    var body: some View {
        let row = ExerciseRowView(definition: item.definition, isYours: item.isYours, accessory: accessory)

        if let onToggle {
            Button(action: onToggle) {
                row
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.pickerRow)
        } else {
            row
        }
    }
}
