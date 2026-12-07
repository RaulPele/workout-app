//
//  ExerciseRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - ExerciseRowView
/// A library exercise as a row in an `ExerciseRowsCardView`: name, muscles and equipment, plus an
/// optional trailing accessory.
struct ExerciseRowView: View {

    // MARK: - Accessory
    enum Accessory: Equatable {
        case none
        /// A round checkbox, for picking several exercises.
        case selection(isSelected: Bool)
        /// Already in the workout being edited: dimmed, with an "In workout" tag.
        case inWorkout
    }

    // MARK: - Properties
    let definition: ExerciseDefinition
    var accessory: Accessory = .none
    var minHeight: CGFloat = 64

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(definition.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text(definition.detailSummary ?? "No muscles or equipment")
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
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
    ExerciseRowsCardView(definitions: [.mockedBBBenchPress, .mockedPullUp, .mockedBBSquats]) { definition in
        switch definition.id {
        case ExerciseDefinition.mockedPullUp.id:
            ExerciseRowView(definition: definition, accessory: .selection(isSelected: true))
        case ExerciseDefinition.mockedBBSquats.id:
            ExerciseRowView(definition: definition, accessory: .inWorkout)
        default:
            ExerciseRowView(definition: definition, accessory: .selection(isSelected: false))
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
