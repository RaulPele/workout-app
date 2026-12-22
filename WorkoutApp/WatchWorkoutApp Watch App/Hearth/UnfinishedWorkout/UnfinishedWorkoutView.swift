//
//  UnfinishedWorkoutView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - UnfinishedWorkoutView
/// Offers a workout that was still open when the app closed. The sheet's close button means "not now":
/// the sets are kept. Discard asks first, because it deletes them for good.
struct UnfinishedWorkoutView: View {

    // MARK: - Properties
    let progress: WorkoutProgress
    let onResume: () -> Void
    let onDiscard: () -> Void

    @State private var isConfirmingDiscard = false

    private var loggedSets: String {
        "\(progress.loggedSetCount) logged \(progress.loggedSetCount == 1 ? "set" : "sets")"
    }

    // MARK: - Body
    var body: some View {
        StatusMessageView(
            title: "Unfinished workout",
            message: "\(progress.template.name) has \(loggedSets).",
            accessibilityID: WatchAccessibilityID.UnfinishedWorkout.message
        ) {
            Button("Resume", action: onResume)
                .buttonStyle(.primaryAction)
                .accessibilityIdentifier(WatchAccessibilityID.UnfinishedWorkout.resume)

            Button("Discard", role: .destructive) {
                isConfirmingDiscard = true
            }
            .buttonStyle(.secondaryAction)
            .accessibilityIdentifier(WatchAccessibilityID.UnfinishedWorkout.discard)
        }
        .confirmationDialog("Discard workout?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button("Discard", role: .destructive, action: onDiscard)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This deletes \(loggedSets) for good.")
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    UnfinishedWorkoutView(progress: .previewWithLoggedSet, onResume: {}, onDiscard: {})
}

private extension WorkoutProgress {
    static var previewWithLoggedSet: WorkoutProgress {
        var progress = WorkoutProgress(template: .mockedWorkoutTemplate, startDate: .now)
        _ = progress.logSet(reps: 5, weight: 70, at: .now)
        return progress
    }
}
#endif
