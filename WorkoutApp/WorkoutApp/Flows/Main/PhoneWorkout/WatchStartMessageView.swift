//
//  WatchStartMessageView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.01.2027.
//

import SwiftUI

// MARK: - WatchStartMessageView
/// An icon, a title and a message, in the middle of the screen that starts a workout on the Watch.
struct WatchStartMessageView: View {

    // MARK: - Properties
    let title: String
    let message: String
    let systemImage: String

    // MARK: - Body
    var body: some View {
        VStack(spacing: 20) {
            EmptyStateIconView(systemImage: systemImage)

            VStack(spacing: 6) {
                Text(title)
                    .appFont(.largeTitle)
                    .foregroundStyle(.textPrimary)
                Text(message)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }
}
