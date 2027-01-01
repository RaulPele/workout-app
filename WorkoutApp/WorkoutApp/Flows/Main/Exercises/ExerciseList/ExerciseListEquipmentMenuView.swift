//
//  ExerciseListEquipmentMenuView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListEquipmentMenuView
/// "Equipment: Any", which opens a menu to pick one.
struct ExerciseListEquipmentMenuView: View {

    // MARK: - Properties
    /// `nil` until the user has said what they have.
    let mine: Set<TrainingEquipment>?
    @Binding var selection: ExerciseListEquipment

    // MARK: - Body
    var body: some View {
        Menu {
            Picker("Equipment", selection: $selection) {
                Text(ExerciseListEquipment.any.title).tag(ExerciseListEquipment.any)
                if let mine {
                    Text("My Equipment").tag(ExerciseListEquipment.mine(mine))
                }
            }

            Picker("Equipment", selection: $selection) {
                ForEach(ExerciseListEquipment.choices, id: \.self) { choice in
                    Text(choice.title)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text("Equipment: \(selection.title)")
                Image(systemName: "chevron.down")
                    .imageScale(.small)
            }
            .appFont(.body)
            .fontWeight(.semibold)
            .foregroundStyle(.textAccent)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .pickerStyle(.inline)
        .labelsHidden()
        .accessibilityLabel("Equipment")
        .accessibilityValue(selection.title)
    }
}
