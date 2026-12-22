//
//  SwapExerciseView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SwapExerciseView
/// The exercises still to come. Picking one does it now and moves the current one after it.
struct SwapExerciseView: View {

    // MARK: - Properties
    let exercises: [Exercise]
    let onSelect: (Exercise) -> Void

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack {
                ForEach(exercises) { exercise in
                    SwapExerciseRow(exercise: exercise) {
                        onSelect(exercise)
                    }
                    .scrollFocusEffect()
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .navigationTitle("Swap for")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    NavigationStack {
        SwapExerciseView(exercises: [.mockedBBBenchPress, .mockedBBSquats]) { _ in }
    }
}
#endif
