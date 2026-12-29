//
//  ExerciseListSeeAllRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListSeeAllRowView
/// "See all 93", the last row of a card that shows only some of its exercises.
struct ExerciseListSeeAllRowView: View {

    // MARK: - Properties
    let count: Int
    /// "See all 93 Chest exercises".
    let spokenTitle: String
    /// Down when the rest shows in the same card.
    var systemImage = "chevron.right"
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text("See all \(count.formatted())")
                    .appFont(.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: systemImage)
                    .appFont(.body)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.textAccent)
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spokenTitle)
    }
}
