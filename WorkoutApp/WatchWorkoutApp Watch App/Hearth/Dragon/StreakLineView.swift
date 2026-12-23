//
//  StreakLineView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 23.12.2026.
//

import SwiftUI

// MARK: - StreakLineView
/// A flame and a few words about the streak, such as "Day 13 of your streak".
struct StreakLineView: View {

    // MARK: - Properties
    let text: String
    /// For where `text` doesn't fit on one line.
    var shortText: String?
    let accessibilityID: String

    // MARK: - Body
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundStyle(.accent)
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                Text(text)
                Text(shortText ?? text)
            }
            .foregroundStyle(.textSecondary)
        }
        .appFont(.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityIdentifier(accessibilityID)
    }
}

// MARK: - Previews
#Preview {
    StreakLineView(text: "13-day streak", accessibilityID: "preview")
}
