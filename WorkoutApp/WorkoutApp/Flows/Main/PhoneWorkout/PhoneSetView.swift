//
//  PhoneSetView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneSetView
/// The set to do now: the exercise, what to aim for, and the weight and reps to log. While a number is typed
/// it shrinks to what fits above the number pad, and it makes room for what the Watch didn't do.
struct PhoneSetView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel
    let focus: FocusState<LogField?>.Binding
    /// Not much height, as on a small iPhone.
    let isCompact: Bool
    /// The height there is. With it, the number fields are also lower when the rest takes too much of it, such as
    /// a name of two lines. They have to be in view next to Log set.
    var availableHeight: CGFloat?

    @State private var topHeight: CGFloat = 0
    @State private var messageHeight: CGFloat = 0
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let spacing: CGFloat = 14
    /// Both number fields at their full height.
    private static let fieldsHeight: CGFloat = 218

    private var hasLowFields: Bool {
        if isTyping || isCompact { return true }
        guard let availableHeight, !isSideways else { return false }
        let message = messageHeight > 0 ? messageHeight + Self.spacing : 0
        return topHeight + message + Self.fieldsHeight + 2 * Self.spacing > availableHeight
    }

    private var isTyping: Bool {
        focus.wrappedValue != nil
    }

    /// The numbers have to be in view next to Log set, so on a sideways iPhone they go beside the exercise.
    private var isSideways: Bool {
        verticalSizeClass == .compact
    }

    /// The last time goes beside the set, instead of under it with the target.
    private var isCondensed: Bool {
        isTyping || isSideways || viewModel.watchNotice != nil || (isCompact && availableHeight != nil)
    }

    private var setAndLastTimeText: String {
        [viewModel.setText, viewModel.lastTimeSet.map { "Last time \($0.text)" }].compactMap(\.self).joined(separator: " · ")
    }

    // MARK: - Body
    var body: some View {
        // The same fields in every layout, or turning the iPhone while typing would put the number pad away.
        let layout = isSideways
            ? AnyLayout(HStackLayout(spacing: 24))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: isTyping || isCompact ? 10 : Self.spacing))

        layout {
            if !isSideways || !isTyping {
                VStack(alignment: .leading, spacing: isCompact ? 10 : Self.spacing) {
                    heading

                    if !isCondensed, viewModel.targetText != nil || viewModel.lastTimeSet != nil {
                        SetTargetTilesView(target: viewModel.targetText, lastTime: viewModel.lastTimeSet)
                    }
                }
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { topHeight = $0 }
            }

            if !isSideways {
                Spacer(minLength: 0)

                message
                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { messageHeight = $0 }
                    .onDisappear { messageHeight = 0 }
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

            Text(isCondensed ? setAndLastTimeText : viewModel.setText)
                .appFont(isTyping || isSideways ? .body : .title)
                .monospacedDigit()
                .foregroundStyle(.textSecondary)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.setTitle)

            if !isTyping {
                SetSegmentsView(
                    loggedSets: viewModel.loggedSets,
                    plannedSetCount: viewModel.plannedSetCount,
                    isCondensed: viewModel.watchNotice != nil
                )
            }

            if isSideways {
                message
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var message: some View {
        if let notice = viewModel.watchNotice {
            WatchNoticeCardView(notice: notice)
        } else if !isTyping, let hint = viewModel.hint {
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
                isCompact: hasLowFields
            )
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.weight)

            LogNumberField(
                title: "Reps",
                unit: viewModel.reps == 1 ? "rep" : "reps",
                format: .reps,
                value: $viewModel.reps,
                field: .reps,
                focus: focus,
                isCompact: hasLowFields
            )
            .accessibilityIdentifier(PhoneWorkoutAccessibilityID.reps)
        }
        .disabled(!viewModel.canControl)
    }
}
