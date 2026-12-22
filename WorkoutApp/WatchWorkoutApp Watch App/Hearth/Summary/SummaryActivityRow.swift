//
//  SummaryActivityRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI
import HealthKit

// MARK: - SummaryActivityRow
/// Today's Activity rings, with what they show spelled out for VoiceOver.
struct SummaryActivityRow: View {

    // MARK: - Properties
    let healthStore: HKHealthStore

    @State private var activity: HKActivitySummary?

    // MARK: - Body
    var body: some View {
        HStack {
            Text("Activity")
                .appFont(.caption)
                .foregroundStyle(.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ActivityRingsView(summary: activity)
                .frame(width: 56, height: 56)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Activity rings")
        .accessibilityValue(activity?.ringsDescription ?? "Not available")
        .accessibilityIdentifier(WatchAccessibilityID.Summary.activity)
        .task {
            activity = await loadToday()
        }
    }

    // MARK: - Private Methods
    private func loadToday() async -> HKActivitySummary? {
        let calendar = Calendar.current
        var today = calendar.dateComponents([.era, .year, .month, .day], from: .now)
        today.calendar = calendar
        let query = HKActivitySummaryQueryDescriptor(predicate: HKQuery.predicateForActivitySummary(with: today))
        return try? await query.result(for: healthStore).first
    }
}

// MARK: - Previews
#Preview {
    SummaryActivityRow(healthStore: HKHealthStore())
        .scenePadding(.horizontal)
}
