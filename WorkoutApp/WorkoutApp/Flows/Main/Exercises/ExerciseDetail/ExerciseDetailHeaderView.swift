//
//  ExerciseDetailHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - ExerciseDetailHeaderView
/// The exercise's name over pills for its muscles and equipment. The screen shows the name here
/// instead of in the navigation bar.
struct ExerciseDetailHeaderView: View {

    // MARK: - Properties
    let name: String
    let tags: [String]

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)

            if !tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(tags.enumerated(), id: \.offset) { _, tag in
                        PillView(text: tag, style: .outline, isMonospaced: false)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        ExerciseDetailHeaderView(name: "Barbell Squat", tags: ["Quadriceps", "Barbell"])
        ExerciseDetailHeaderView(name: "Old exercise", tags: [])
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
