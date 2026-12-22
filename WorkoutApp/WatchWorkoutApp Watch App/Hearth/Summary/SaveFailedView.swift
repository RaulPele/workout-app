//
//  SaveFailedView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SaveFailedView
/// Shown instead of the summary when Apple Health didn't save the workout. The logged sets still go to
/// the iPhone, so it says so.
struct SaveFailedView: View {

    // MARK: - Properties
    let hasLoggedSets: Bool
    let onDone: () -> Void

    // MARK: - Body
    var body: some View {
        StatusMessageView(
            systemImage: "exclamationmark.triangle.fill",
            title: "Not saved to Health",
            message: hasLoggedSets ? "Your sets still go to your iPhone." : "This workout had no logged sets.",
            accessibilityID: WatchAccessibilityID.Summary.notSaved
        ) {
            Button("Done", action: onDone)
                .buttonStyle(.primaryAction)
                .accessibilityIdentifier(WatchAccessibilityID.Summary.done)
        }
    }
}

// MARK: - Previews
#Preview("With sets") {
    SaveFailedView(hasLoggedSets: true, onDone: {})
}

#Preview("No sets") {
    SaveFailedView(hasLoggedSets: false, onDone: {})
}
