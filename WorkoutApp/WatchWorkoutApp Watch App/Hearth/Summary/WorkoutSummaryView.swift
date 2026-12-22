//
//  WorkoutSummaryView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI
import HealthKit

// MARK: - WorkoutSummaryView
/// A saved workout's totals and today's Activity rings.
struct WorkoutSummaryView: View {

    // MARK: - Properties
    let summary: WorkoutSummary
    let healthStore: HKHealthStore
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text(summary.title)
                    .appFont(.cardTitle)
                    .foregroundStyle(.textPrimary)
                    // A long name gets smaller rather than push the totals off the screen.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
                    .minimumScaleFactor(0.75)
                    .accessibilityAddTraits(.isHeader)

                ForEach(summary.stats) { stat in
                    Divider()
                        .overlay(.border)
                    SummaryStatRow(stat: stat)
                }

                Divider()
                    .overlay(.border)
                SummaryActivityRow(healthStore: healthStore)

                Button("Done", action: onDone)
                    .buttonStyle(.primaryAction)
                    .accessibilityIdentifier(WatchAccessibilityID.Summary.done)
            }
            .scenePadding(.horizontal)
        }
        .navigationTitle("Summary")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews
#if DEBUG
#Preview("Full workout") {
    NavigationStack {
        WorkoutSummaryView(summary: .mocked, healthStore: HKHealthStore(), onDone: {})
    }
}

#Preview("Nothing logged") {
    NavigationStack {
        WorkoutSummaryView(summary: .mockedEmpty, healthStore: HKHealthStore(), onDone: {})
    }
}
#endif
