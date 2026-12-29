//
//  ExerciseListSectionHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - ExerciseListSectionHeaderView
/// The small uppercase label over a group of library rows: "RECENTLY TRAINED", "CHEST".
struct ExerciseListSectionHeaderView: View {

    // MARK: - Properties
    let title: String

    // MARK: - Body
    var body: some View {
        Text(title)
            .appFont(.caption)
            .fontWeight(.semibold)
            .textCase(.uppercase)
            .tracking(0.7)
            .foregroundStyle(.textSecondary)
            .accessibilityAddTraits(.isHeader)
    }
}
