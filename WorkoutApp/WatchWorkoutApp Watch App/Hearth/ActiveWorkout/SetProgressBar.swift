//
//  SetProgressBar.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - SetProgressBar
/// One segment per set of the exercise: done in accent, the current one half-tinted, the rest empty.
/// Decoration for the "Set 2 of 4" beside it, so VoiceOver skips it.
struct SetProgressBar: View {

    // MARK: - Properties
    let currentSet: Int
    let totalSets: Int

    // MARK: - Body
    var body: some View {
        HStack(spacing: totalSets > 10 ? 2 : 3) {
            ForEach(1...max(totalSets, 1), id: \.self) { set in
                Capsule()
                    .fill(style(for: set))
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }

    // MARK: - Private Methods
    private func style(for set: Int) -> AnyShapeStyle {
        if set < currentSet {
            AnyShapeStyle(.accent)
        } else if set == currentSet {
            AnyShapeStyle(.accent.opacity(0.45))
        } else {
            AnyShapeStyle(.track)
        }
    }
}

// MARK: - Previews
#Preview {
    VStack {
        SetProgressBar(currentSet: 2, totalSets: 4)
        SetProgressBar(currentSet: 14, totalSets: 20)
    }
    .scenePadding(.horizontal)
}
