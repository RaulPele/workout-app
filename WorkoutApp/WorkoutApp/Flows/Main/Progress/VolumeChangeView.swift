//
//  VolumeChangeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import SwiftUI

// MARK: - VolumeChangeView
/// "+8% vs last week" with a teal up arrow; a plain down arrow when it went down, an equals sign
/// when it held.
struct VolumeChangeView: View {

    // MARK: - Properties
    let change: VolumeChange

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
