//
//  StatTileView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import SwiftUI

// MARK: - StatTileView
/// A compact tile showing one number with a label, e.g. "17 · sets".
struct StatTileView: View {

    // MARK: - Properties
    let value: String
    let label: String
    var systemImage: String?

    // MARK: - Body
    var body: some View {
        VStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .appFont(.caption)
                    .foregroundStyle(.accent)
            }

            Text(value)
                .appFont(.stat)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(.textPrimary)

            Text(label)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surface, in: .rect(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.border, lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}

// MARK: - Previews
#Preview {
    HStack {
        StatTileView(value: "5", label: "exercises")
        StatTileView(value: "17", label: "sets")
        StatTileView(value: "52m", label: "duration", systemImage: "timer")
    }
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
