//
//  ExerciseListSeeAllRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - ExerciseListSeeAllRowView
/// "See all 93", the last row of a muscle's section.
struct ExerciseListSeeAllRowView: View {

    // MARK: - Properties
    let seeAll: ExerciseListSection.SeeAll
    let action: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text("See all \(seeAll.count.formatted())")
                    .appFont(.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .appFont(.body)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.textAccent)
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("See all \(seeAll.count) \(seeAll.muscle.displayName) exercises")
    }
}
