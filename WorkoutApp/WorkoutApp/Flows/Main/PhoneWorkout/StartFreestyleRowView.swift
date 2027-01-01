//
//  StartFreestyleRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import SwiftUI

// MARK: - StartFreestyleRowView
/// Starts a freestyle workout from a row of Home's start card.
struct StartFreestyleRowView: View {

    // MARK: - Properties
    let onStart: () -> Void

    // MARK: - Body
    var body: some View {
        Button(action: onStart) {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .bold()
                    .foregroundStyle(.accent)
                // Under each other when the text is too large to fit next to each other.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        title
                        Spacer(minLength: 0)
                        subtitle
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        title
                        subtitle
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .appFont(.headline)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Start Freestyle")
        .accessibilityHint("Add exercises as you go")
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.startFreestyleOnHome)
    }

    // MARK: - Private Views
    private var title: some View {
        Text("Start Freestyle")
            .foregroundStyle(.textPrimary)
    }

    private var subtitle: some View {
        Text("Add exercises as you go")
            .appFont(.caption)
            .foregroundStyle(.textSecondary)
    }
}
