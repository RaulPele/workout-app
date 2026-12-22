//
//  LoadingMessageView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 19.12.2026.
//

import SwiftUI

// MARK: - LoadingMessageView
/// A screen that is waiting for something: a spinner over what it's waiting for.
struct LoadingMessageView: View {

    // MARK: - Properties
    let message: String
    let accessibilityID: String

    // MARK: - Body
    var body: some View {
        VStack {
            // The Watch's spinner fills the space it gets, which would push the text away.
            ActivityIndicator(color: .accent)
                .fixedSize()

            Text(message)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .scenePadding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(message)
        .accessibilityIdentifier(accessibilityID)
    }
}

// MARK: - Previews
#Preview {
    LoadingMessageView(message: "Loading workouts", accessibilityID: "preview")
}
