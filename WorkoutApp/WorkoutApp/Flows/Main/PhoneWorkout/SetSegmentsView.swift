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
    /// `nil` when nothing is planned: then there's a segment for each logged set and one for the next.
    let plannedSetCount: Int?
    /// Leaves the values out, when something else needs their room.
    var isCondensed = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var showsValues: Bool {
        !isCondensed && segmentCount <= 5 && dynamicTypeSize < .xxxLarge
    }

    private var segmentCount: Int {
        plannedSetCount ?? loggedSets.count + 1
    }

    private var accessibilityValue: String {
        let count = plannedSetCount.map { "\(loggedSets.count) of \($0) sets done" }
            ?? "\(loggedSets.count) \(loggedSets.count == 1 ? "set" : "sets") done"
        let sets = loggedSets.map { LastTimeSet(reps: $0.reps, weight: $0.weight).spokenText }
        return ([count] + sets).joined(separator: ". ")
    }

    // MARK: - Body
    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            ForEach(0..<segmentCount, id: \.self) { index in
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
