//
//  HealthAccessMessageView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - HealthAccessMessageView
/// What the Health access screen says, behind the system's request and after it was declined.
struct HealthAccessMessageView: View {

    // MARK: - Body
    var body: some View {
        StatusMessageView(
            systemImage: "heart.fill",
            title: "Allow Health access",
            message: "To save your workouts, allow access in the Health app on your iPhone.",
            accessibilityID: WatchAccessibilityID.HealthAccess.message
        )
    }
}

// MARK: - Previews
#Preview {
    HealthAccessMessageView()
}
