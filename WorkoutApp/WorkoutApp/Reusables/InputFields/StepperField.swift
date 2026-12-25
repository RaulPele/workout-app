//
//  StepperField.swift
//  WorkoutApp
//
//  Created by Raul Pele on 02.04.2026.
//

import SwiftUI

// MARK: - StepperField
/// A labelled number with minus and plus buttons, in a `surfaceRaised` box that fills the width
/// it's given. The buttons turn off at the ends of `range`.
struct StepperField: View {

    // MARK: - Properties
    let label: String
    @Binding var value: Int
    var range: ClosedRange<Int> = 0...999
    var step: Int = 1
    var formatValue: ((Int) -> String)? = nil
    var onValueTapped: (() -> Void)? = nil

    // MARK: - Body
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .fontWeight(.semibold)
                .appFont(.caption)
                .foregroundStyle(.textSecondary)

            HStack(spacing: 4) {
                Button("Decrease \(label)", systemImage: "minus") {
                    value = max(value - step, range.lowerBound)
                }
                .disabled(value <= range.lowerBound)

                StepperValueView(
                    text: formatValue?(value) ?? "\(value)",
                    onTapped: onValueTapped
                )
                .frame(maxWidth: .infinity)

                Button("Increase \(label)", systemImage: "plus") {
                    value = min(value + step, range.upperBound)
                }
                .disabled(value >= range.upperBound)
            }
            .buttonStyle(.icon(.tonal))
        }
        .padding(EdgeInsets(top: 8, leading: 6, bottom: 6, trailing: 6))
        .frame(maxWidth: .infinity)
        .background(Color.surfaceRaised, in: .rect(cornerRadius: 16, style: .continuous))
        .animation(.snappy, value: value)
        .sensoryFeedback(.selection, trigger: value)
    }
}

// MARK: - StepperValueView
/// The stepper's number. Tappable when the stepper offers another way to enter it.
private struct StepperValueView: View {

    // MARK: - Properties
    let text: String
    let onTapped: (() -> Void)?

    // MARK: - Body
    var body: some View {
        let valueText = Text(text)
            .monospacedDigit()
            .appFont(.title)
            .foregroundStyle(.textPrimary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .contentTransition(.numericText())

        if let onTapped {
            Button(action: onTapped) {
                valueText
            }
            .buttonStyle(.plain)
        } else {
            valueText
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 8) {
        HStack(spacing: 8) {
            StepperField(label: "Sets", value: .constant(1), range: 1...20)
            StepperField(label: "Reps", value: .constant(10), range: 1...100)
        }

        StepperField(
            label: "Rest",
            value: .constant(120),
            range: 0...600,
            step: 15,
            formatValue: { TimeInterval($0).restFormatted }
        )
    }
    .cardStyle()
    .padding()
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
