//
//  ExerciseHeaderChevronView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - ExerciseHeaderChevronView
/// The chevron that marks an exercise card's header as a link to the exercise's progress.
struct ExerciseHeaderChevronView: View {

    // MARK: - Body
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(.textSecondary)
            .accessibilityHidden(true)
    }
}
