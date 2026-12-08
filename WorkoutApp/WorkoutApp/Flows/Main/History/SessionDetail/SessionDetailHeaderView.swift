//
//  SessionDetailHeaderView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SessionDetailHeaderView
/// When the session happened, over the workout's name. The screen shows the name here instead of
/// in the navigation bar.
struct SessionDetailHeaderView: View {

    // MARK: - Properties
    let title: String
    /// "Sunday 6 December · 18:02–18:56". Hidden when `nil`.
    let dateText: String?

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let dateText {
                Text(dateText)
                    .appFont(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.textSecondary)
            }

            Text(title)
                .appFont(.largeTitle)
                .foregroundStyle(.textPrimary)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
