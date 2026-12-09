//
//  HomeNewWorkoutPromptView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import SwiftUI

// MARK: - HomeNewWorkoutPromptView
/// Under the week card when there are sessions but no workouts left to start on the Watch: a line
/// saying so and "Create a Workout".
struct HomeNewWorkoutPromptView: View {

    // MARK: - Properties
    let onCreate: () -> Void

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("There are no workouts to start on your Apple Watch.")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            DashedActionCard(title: "Create a Workout", action: onCreate)
        }
    }
}

// MARK: - Previews
#Preview {
    HomeNewWorkoutPromptView {}
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
