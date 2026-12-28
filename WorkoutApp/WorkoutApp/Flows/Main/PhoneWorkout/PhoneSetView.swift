//
//  PhoneSetView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneSetView
/// The set to do now: the exercise, what to aim for, and the weight and reps to log. While a number is typed
/// it shrinks to what fits above the number pad.
struct PhoneSetView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel
    let focus: FocusState<LogField?>.Binding
    /// Not much height, as on a small iPhone.
    let isCompact: Bool

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isTyping: Bool {
        focus.wrappedValue != nil
    }

    /// The numbers have to be in view next to Log set, so on a sideways iPhone they go beside the exercise.
    private var isSideways: Bool {
        verticalSizeClass == .compact
    }

    private var setText: String {
        "Set \(viewModel.currentSetNumber) of \(viewModel.plannedSetCount)"
    }

    private var setAndLastTimeText: String {
        [setText, viewModel.lastTimeSet.map { "Last time \($0.text)" }].compactMap(\.self).joined(separator: " · ")
    }

    // MARK: - Body
    var body: some View {
        // The same fields in every layout, or turning the iPhone while typing would put the number pad away.
        let layout = isSideways
            ? AnyLayout(HStackLayout(spacing: 24))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: isTyping || isCompact ? 10 : 14))

        layout {
            if !isSideways || !isTyping {
                heading
            }

            if !isSideways {
                if !isTyping {
                    SetTargetTilesView(target: viewModel.targetText, lastTime: viewModel.lastTimeSet)
                }

                Spacer(minLength: 0)

                if !isTyping {
                    hint
                }
            }

            fields
        }
    }

    // MARK: - Private Views
    private var heading: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.exercise?.name ?? viewModel.workoutName)
                .appFont(isTyping ? .stat : .largeTitle)
                .foregroundStyle(.textPrimary)
                .lineLimit(isTyping ? 1 : nil)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.exerciseName)

            Text(isTyping || isSideways ? setAndLastTimeText : setText)
                .appFont(isTyping || isSideways ? .body : .title)
                .monospacedDigit()
                .foregroundStyle(.textSecondary)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.setTitle)

            if !isTyping {
                SetSegmentsView(loggedSets: viewModel.loggedSets, plannedSetCount: viewModel.plannedSetCount)
            }

            if isSideways {
                hint
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var hint: some View {
        if let hint = viewModel.hint {
            Text(hint)
                .appFont(.body)
                .foregroundStyle(.textSecondary)
                .frame(maxWidth: .infinity, alignment: isSideways ? .leading : .center)
                .multilineTextAlignment(isSideways ? .leading : .center)
        }
    }

    private var fields: some View {
        let layout = isSideways && isTyping
            ? AnyLayout(HStackLayout(spacing: 10))
            : AnyLayout(VStackLayout(spacing: 10))

        return layout {
            LogNumberField(
                title: "Weight",
                unit: "kg",
                format: .weight,
                value: $viewModel.weight,
                field: .weight,
                focus: focus,
                isCompact: isTyping || isCompact
            )
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.weight)

            LogNumberField(
                title: "Reps",
                unit: viewModel.reps == 1 ? "rep" : "reps",
                format: .reps,
                value: $viewModel.reps,
                field: .reps,
                focus: focus,
                isCompact: isTyping || isCompact
            )
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.reps)
        }
    }
}
