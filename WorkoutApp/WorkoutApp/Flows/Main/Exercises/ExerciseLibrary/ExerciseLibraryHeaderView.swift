//
//  ExerciseLibraryHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - ExerciseLibraryHeaderView
/// The Exercises tab's header, in place of a navigation bar: the title and the New Exercise button.
struct ExerciseLibraryHeaderView: View {

    // MARK: - Properties
    let onNewExercise: () -> Void

    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            Text("Exercises")
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button("New Exercise", systemImage: "plus", action: onNewExercise)
                .buttonStyle(.icon(.primary))
        }
    }
}

// MARK: - Previews
#Preview {
    ExerciseLibraryHeaderView {}
        .padding(.horizontal, 20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
