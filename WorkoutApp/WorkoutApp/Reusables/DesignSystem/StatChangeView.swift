//
//  StatChangeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - StatChangeView
/// "+8% vs last week" with a teal up arrow; a plain down arrow when it went down (a lighter week
/// isn't a failure), an equals sign when it held.
struct StatChangeView: View {

    // MARK: - Properties
    let change: StatChange

    private var systemImage: String {
        switch change.direction {
        case .up: "arrow.up"
        case .down: "arrow.down"
        case .same: "equal"
        }
    }

    // MARK: - Body
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .imageScale(.small)
                .fontWeight(.bold)
                .foregroundStyle(change.direction == .up ? Color.success : Color.textSecondary)

            Text(change.text)
                .monospacedDigit()
                .foregroundStyle(.textSecondary)
        }
        .appFont(.caption)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(change.accessibilityLabel)
    }
}

// MARK: - Previews
#Preview {
    VStack(alignment: .leading, spacing: 12) {
        StatChangeView(change: StatChange(direction: .up, text: "+8% vs last week", accessibilityLabel: "Up 8%"))
        StatChangeView(change: StatChange(direction: .down, text: "\u{2212}19 min", accessibilityLabel: "19 minutes less"))
        StatChangeView(change: StatChange(direction: .same, text: "Same", accessibilityLabel: "About the same"))
    }
    .padding(20)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground)
}
