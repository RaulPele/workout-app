//
//  NoExercisesView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - NoExercisesView
/// Shown when the workout that was started has no exercises.
struct NoExercisesView: View {

    // MARK: - Body
    var body: some View {
        StatusMessageView(
            systemImage: "dumbbell.fill",
            title: "No exercises",
            message: "Add some on your iPhone. Swipe right to end this workout.",
            accessibilityID: WatchAccessibilityID.ActiveSet.noExercises
        )
    }
}

// MARK: - Previews
#Preview {
    NoExercisesView()
}
