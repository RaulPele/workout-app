//
//  WorkoutStartErrorView.swift
//  WatchWorkoutApp Watch App
//

import SwiftUI

/// Shown in place of the workout pages when the HealthKit session fails to start.
struct WorkoutStartErrorView: View {

    // MARK: - Properties
    let message: String
    let onRetry: () -> Void
    let onCancel: () -> Void

    // MARK: - Body
    var body: some View {
        StatusMessageView(
            systemImage: "exclamationmark.triangle.fill",
            title: "Couldn't start",
            message: message,
            accessibilityID: WatchAccessibilityID.StartError.message
        ) {
            // Side by side, so both show without scrolling at 40 mm; stacked if they ever don't fit.
            ViewThatFits(in: .horizontal) {
                HStack {
                    StartErrorBackButton(action: onCancel)
                    StartErrorRetryButton(action: onRetry)
                }
                VStack {
                    StartErrorRetryButton(action: onRetry)
                    StartErrorBackButton(action: onCancel)
                }
            }
        }
    }
}

// MARK: - StartErrorRetryButton
private struct StartErrorRetryButton: View {
    let action: () -> Void

    var body: some View {
        Button("Retry", action: action)
            .buttonStyle(.primaryAction)
            .accessibilityIdentifier(WatchAccessibilityID.StartError.retry)
    }
}

// MARK: - StartErrorBackButton
private struct StartErrorBackButton: View {
    let action: () -> Void

    var body: some View {
        Button("Back", role: .cancel, action: action)
            .buttonStyle(.secondaryAction)
            .accessibilityIdentifier(WatchAccessibilityID.StartError.back)
    }
}

// MARK: - Previews
#if DEBUG
#Preview {
    WorkoutStartErrorView(
        message: "Check that Health access is allowed for this app, then try again.",
        onRetry: {},
        onCancel: {}
    )
}
#endif
