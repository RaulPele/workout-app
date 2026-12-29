//
//  RestTimeStepperView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RestTimeStepperView
/// The rest time, big, between − and +. It looks like the weight and the reps of a set, without the number pad.
struct RestTimeStepperView: View {

    // MARK: - Properties
    let viewModel: RestTimeViewModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let buttonSize: CGFloat = 64

    // MARK: - Body
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)

        content
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 104)
            .background(Color.surface, in: shape)
            .overlay {
                shape.strokeBorder(Color.border, lineWidth: 1)
            }
            .animation(.snappy, value: viewModel.seconds)
            .sensoryFeedback(.selection, trigger: viewModel.seconds)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Rest time")
            .accessibilityValue(viewModel.spokenText)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: viewModel.handleIncreaseTapped()
                case .decrement: viewModel.handleDecreaseTapped()
                @unknown default: break
                }
            }
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.restTime)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var content: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 12) {
                time
                HStack {
                    decreaseButton
                    Spacer()
                    increaseButton
                }
            }
        } else {
            HStack(spacing: 8) {
                decreaseButton
                time
                increaseButton
            }
        }
    }

    private var time: some View {
        Text(viewModel.text)
            .appFont(.logNumber)
            .foregroundStyle(.textPrimary)
            .contentTransition(.numericText())
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity)
    }

    private var decreaseButton: some View {
        LogStepButton(
            title: "Decrease rest time",
            systemImage: "minus",
            size: buttonSize,
            action: viewModel.handleDecreaseTapped
        )
        .disabled(!viewModel.canDecrease)
    }

    private var increaseButton: some View {
        LogStepButton(
            title: "Increase rest time",
            systemImage: "plus",
            size: buttonSize,
            action: viewModel.handleIncreaseTapped
        )
        .disabled(!viewModel.canIncrease)
    }
}
