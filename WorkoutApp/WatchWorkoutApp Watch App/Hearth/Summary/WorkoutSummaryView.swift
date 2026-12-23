//
//  WorkoutSummaryView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI
import HealthKit
import WatchKit

// MARK: - WorkoutSummaryView
/// A saved workout's totals and today's Activity rings.
struct WorkoutSummaryView: View {

    // MARK: - Properties
    let summary: WorkoutSummary
    let healthStore: HKHealthStore
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var showsDragon: Bool {
        !WKInterfaceDevice.current().hasSmallScreen && !dynamicTypeSize.isAccessibilitySize
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                if showsDragon, let celebration = summary.celebration {
                    Image(celebration.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: WKInterfaceDevice.current().screenBounds.height * 0.27)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }

                Text(summary.title)
                    .appFont(.cardTitle)
                    .foregroundStyle(.textPrimary)
                    // A long name gets smaller rather than push the totals off the screen.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 3)
                    .minimumScaleFactor(0.75)
                    .accessibilityAddTraits(.isHeader)

                if let celebration = summary.celebration {
                    StreakLineView(
                        text: celebration.streakText,
                        shortText: celebration.shortStreakText,
                        accessibilityID: WatchAccessibilityID.Summary.streak
                    )
                }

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
