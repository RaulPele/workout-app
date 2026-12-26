//
//  LogNumberField.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - LogNumberField
/// The weight or the reps of the set: a big number between − and +. A tap on the number brings up the number
/// pad; the number stays as a placeholder until something is typed, and comes back if nothing is.
struct LogNumberField: View {

    // MARK: - Properties
    let title: String
    let unit: String
    let format: LogNumberFormat
    @Binding var value: Double
    let field: LogField
    let focus: FocusState<LogField?>.Binding
    /// Lower, for a small iPhone or to leave room for the number pad.
    var isCompact = false

    @State private var text = ""
    @State private var valueBeforeTyping: Double = 0
    @State private var stepCount = 0

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var buttonSize: CGFloat {
        isCompact ? 56 : 64
    }

    private var isFocused: Bool {
        focus.wrappedValue == field
    }

    private var textBinding: Binding<String> {
        Binding(
            get: { isFocused ? text : format.text(for: value) },
            set: { newText in
                if isFocused { text = newText }
            }
        )
    }

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)

        content
            .padding(.horizontal, 16)
            .padding(.vertical, isCompact ? 6 : 12)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 68 : 104)
            .background(Color.surface, in: shape)
            .background(Color.appBackground, in: shape)
            .overlay {
                shape
                    .fill(Color.accent.opacity(isFocused ? 0.12 : 0))
                    .strokeBorder(isFocused ? Color.accent : Color.border, lineWidth: isFocused ? 2 : 1)
                    .allowsHitTesting(false)
            }
            .animation(.snappy(duration: 0.2), value: isFocused)
            .onChange(of: isFocused) { _, _ in
                text = ""
                valueBeforeTyping = value
            }
            .onChange(of: text) { _, newText in
                textDidChange(to: newText)
            }
            .onChange(of: value) { _, newValue in
                valueDidChange(to: newValue)
            }
            .sensoryFeedback(.selection, trigger: stepCount)
            .accessibilityElement(children: isFocused ? .contain : .ignore)
            .accessibilityLabel(title)
            .accessibilityValue("\(format.text(for: value)) \(unit)")
            .accessibilityHint("Double-tap to type it")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: step(to: format.increased(value))
                case .decrement: step(to: format.decreased(value))
                @unknown default: break
                }
            }
            .accessibilityAction {
                focus.wrappedValue = field
            }
    }

    // MARK: - Private Views
    @ViewBuilder
    private var content: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 12) {
                number
                HStack {
                    decreaseButton
                    Spacer()
                    increaseButton
                }
            }
        } else {
            HStack(spacing: 8) {
                decreaseButton
                number
                    .frame(height: buttonSize)
                increaseButton
            }
        }
    }

    private var number: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            // The text sizes the number and the field goes over it: a text field on its own takes all the
            // width there is, which would push the unit away.
            Text(isFocused && !text.isEmpty ? text : format.text(for: value))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 3)
                .hidden()
                .overlay {
                    TextField(
                        title,
                        text: textBinding,
                        prompt: Text(format.text(for: value)).foregroundStyle(.textSecondary)
                    )
                    .focused(focus, equals: field)
                    .keyboardType(format.allowsDecimal ? .decimalPad : .numberPad)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                    .tint(.accent)
                }
                .appFont(.logNumber)
                .foregroundStyle(.textPrimary)

            Text(unit)
                .appFont(.headline)
                .foregroundStyle(.textSecondary)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .frame(maxWidth: .infinity, minHeight: buttonSize)
        .contentShape(.rect)
        .onTapGesture {
            focus.wrappedValue = field
        }
    }

    private var decreaseButton: some View {
        LogStepButton(title: "Decrease \(title)", systemImage: "minus", size: buttonSize) {
            step(to: format.decreased(value))
        }
        .disabled(value <= format.range.lowerBound)
    }

    private var increaseButton: some View {
        LogStepButton(title: "Increase \(title)", systemImage: "plus", size: buttonSize) {
            step(to: format.increased(value))
        }
        .disabled(value >= format.range.upperBound)
    }

    // MARK: - Private Methods
    private func step(to newValue: Double) {
        value = newValue
        stepCount += 1
    }

    private func textDidChange(to newText: String) {
        guard isFocused else { return }
        let filtered = format.filtered(newText)
        guard filtered == newText else {
            text = filtered // comes back here
            return
        }
        value = format.value(from: newText) ?? valueBeforeTyping
    }

    /// Another way in than typing, such as + while the number pad is up.
    private func valueDidChange(to newValue: Double) {
        guard isFocused, (format.value(from: text) ?? valueBeforeTyping) != newValue else { return }
        text = format.text(for: newValue)
    }
}

// MARK: - LogStepButton
private struct LogStepButton: View {
    let title: String
    let systemImage: String
    let size: CGFloat
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .appFont(.title)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(isEnabled ? .textPrimary : .textDisabled)
            .frame(width: size, height: size)
            .background(Color.track, in: .circle)
            .contentShape(.circle)
            .buttonStyle(.plain)
            .buttonRepeatBehavior(.enabled)
    }
}
