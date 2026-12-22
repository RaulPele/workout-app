//
//  LogSetField.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import SwiftUI

// MARK: - LogSetField
/// A number the Crown changes while the field is focused. − and + do the same by touch, and only show on
/// the focused field, so it's clear which one the Crown turns.
struct LogSetField: View {

    // MARK: - Properties
    let name: String
    let unit: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let isFocused: Bool

    /// Rounded to a step, because the Crown passes through the values in between.
    private var valueText: String {
        value.rounded(toMultipleOf: step).formatted(.number.precision(.fractionLength(0...1)))
    }

    // MARK: - Body
    var body: some View {
        HStack(spacing: 0) {
            if isFocused {
                LogSetStepButton(systemImage: "minus") { change(by: -step) }
            }

            ViewThatFits(in: .horizontal) {
                LogSetValueView(value: valueText, unit: unit, style: .stat, isFocused: isFocused)
                LogSetValueView(value: valueText, unit: unit, style: .cardTitle, isFocused: isFocused)
                LogSetValueView(value: valueText, unit: nil, style: .cardTitle, isFocused: isFocused)
            }
            .frame(maxWidth: .infinity)

            if isFocused {
                LogSetStepButton(systemImage: "plus") { change(by: step) }
            }
        }
        .frame(minHeight: 44)
        .background(isFocused ? AnyShapeStyle(.accent.opacity(0.12)) : AnyShapeStyle(.surface), in: .capsule)
        .overlay {
            Capsule()
                .strokeBorder(.accent, lineWidth: isFocused ? 2 : 0)
        }
        .contentShape(.capsule)
        .focusable()
        .digitalCrownRotation(
            $value,
            from: range.lowerBound,
            through: range.upperBound,
            by: step,
            sensitivity: .medium
        )
        // One adjustable element, so VoiceOver doesn't stop at − and + as well.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue("\(valueText) \(unit)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(by: step)
            case .decrement: change(by: -step)
            @unknown default: break
            }
        }
    }

    // MARK: - Private Methods
    private func change(by amount: Double) {
        value = min(max(value + amount, range.lowerBound), range.upperBound)
    }
}
