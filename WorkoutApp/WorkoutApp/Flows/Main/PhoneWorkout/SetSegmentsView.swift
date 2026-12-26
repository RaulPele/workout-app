//
//  SetSegmentsView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - SetSegmentsView
/// The exercise's sets as a row of short bars: done, current and still to come. The done ones say what was
/// logged, when there's room.
struct SetSegmentsView: View {

    // MARK: - Properties
    let loggedSets: [PerformedSet]
    let plannedSetCount: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var showsValues: Bool {
        plannedSetCount <= 5 && dynamicTypeSize < .xxxLarge
    }

    private var accessibilityValue: String {
        let sets = loggedSets.map { LastTimeSet(reps: $0.reps, weight: $0.weight).spokenText }
        return (["\(loggedSets.count) of \(plannedSetCount) sets done"] + sets).joined(separator: ". ")
    }

    // MARK: - Body
    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            ForEach(0..<plannedSetCount, id: \.self) { index in
                VStack(alignment: .leading, spacing: 5) {
                    Capsule()
                        .fill(color(at: index))
                        .frame(height: 8)

                    if showsValues {
                        // A space keeps the row's height before the first set is logged.
                        Text(loggedSets.indices.contains(index) ? loggedSets[index].weightAndRepsText : " ")
                            .appFont(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sets")
        .accessibilityValue(accessibilityValue)
    }

    // MARK: - Private Methods
    private func color(at index: Int) -> Color {
        if index < loggedSets.count { return .accent }
        return index == loggedSets.count ? .accent.opacity(0.45) : .track
    }
}
