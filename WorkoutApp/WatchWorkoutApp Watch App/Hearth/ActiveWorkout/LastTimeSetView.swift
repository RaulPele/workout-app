//
//  LastTimeSetView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 23.12.2026.
//

import SwiftUI

// MARK: - LastTimeSetView
/// "Last time 80 kg × 6", or "Last 102.5 kg × 12" where that doesn't fit on one line.
struct LastTimeSetView: View {

    // MARK: - Properties
    let lastTimeSet: LastTimeSet

    private var value: Text {
        Text(lastTimeSet.text)
            .foregroundStyle(.textPrimary)
    }

    // MARK: - Body
    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text("Last time \(value)")
            Text("Last \(value)")
        }
        .foregroundStyle(.textSecondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last time, \(lastTimeSet.spokenText)")
        .accessibilityIdentifier(WatchAccessibilityID.ActiveSet.lastTime)
    }
}

// MARK: - Previews
#Preview {
    VStack(alignment: .leading) {
        LastTimeSetView(lastTimeSet: LastTimeSet(reps: 6, weight: 80))
        LastTimeSetView(lastTimeSet: LastTimeSet(reps: 12, weight: 102.5))
        LastTimeSetView(lastTimeSet: LastTimeSet(reps: 8, weight: 0))
    }
    .appFont(.body)
    .scenePadding(.horizontal)
}
