//
//  ActiveEnergyRow.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - ActiveEnergyRow
/// The active energy so far, in the unit the user's region uses for workouts.
struct ActiveEnergyRow: View {

    // MARK: - Properties
    let energy: Measurement<UnitEnergy>

    /// The number and its unit apart, so each gets its own size.
    private var parts: (value: String, unit: String) {
        let text = energy.formatted(style(width: .abbreviated).attributed)
        func part(_ component: AttributeScopes.FoundationAttributes.MeasurementAttribute.Component) -> String {
            text.runs
                .filter { $0.measurement == component }
                .map { String(text[$0.range].characters) }
                .joined()
        }
        return (part(.value), part(.unit))
    }

    // MARK: - Body
    var body: some View {
        MetricRow(systemImage: "flame.fill", tint: .accent, value: parts.value, unit: parts.unit)
            .accessibilityLabel("Active energy")
            .accessibilityValue(energy.formatted(style(width: .wide)))
    }

    // MARK: - Private Methods
    private func style(width: Measurement<UnitEnergy>.FormatStyle.UnitWidth) -> Measurement<UnitEnergy>.FormatStyle {
        .measurement(width: width, usage: .workout, numberFormatStyle: .number.precision(.fractionLength(0)))
    }
}
