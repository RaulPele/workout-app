//
//  ExerciseRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseRowView
/// An exercise as a row in a card: name, muscles and equipment, plus an optional trailing accessory.
struct ExerciseRowView: View {

    // MARK: - Accessory
    enum Accessory: Equatable {
        case none
        /// Opens something.
        case chevron
        /// Takes another exercise's place.
        case swap
        /// A round checkbox, for picking several exercises.
        case selection(isSelected: Bool)
        /// Already in the workout being edited: dimmed, with an "In workout" tag.
        case inWorkout
    }

    // MARK: - Properties
    let definition: ExerciseDefinition
    /// Marks an exercise the user made, in a list that has built-in ones too.
    var isYours = false
    /// The muscle the row is listed under, which it doesn't repeat.
    var listedMuscle: MuscleGroup?
    var accessory: Accessory = .none
    var minHeight: CGFloat = 60

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(definition.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                ExerciseDetailLineView(definition: definition, isYours: isYours, listedMuscle: listedMuscle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(accessory == .inWorkout ? 0.6 : 1)

            ExerciseRowAccessoryView(accessory: accessory)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minHeight: minHeight)
        // A fill of its own so the row lifts cleanly into a context menu preview.
        .background(Color.surface)
        .contentShape(.rect)
        .animation(.snappy, value: accessory)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(accessory == .selection(isSelected: true) ? .isSelected : [])
    }
}

// MARK: - Previews
#Preview {
    RowsCardView(items: [ExerciseDefinition.mockedBBBenchPress, .mockedPullUp, .mockedBBSquats]) { definition in
        switch definition.id {
        case ExerciseDefinition.mockedPullUp.id:
            ExerciseRowView(definition: definition, accessory: .selection(isSelected: true))
        case ExerciseDefinition.mockedBBSquats.id:
            ExerciseRowView(definition: definition, accessory: .inWorkout)
        default:
            ExerciseRowView(definition: definition, isYours: true, accessory: .selection(isSelected: false))
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
