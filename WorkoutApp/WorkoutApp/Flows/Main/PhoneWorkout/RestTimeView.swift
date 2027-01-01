//
//  RestTimeView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import SwiftUI

// MARK: - RestTimeView
/// Changes the rest time of a freestyle workout, in a sheet as high as what's in it. It says what's left of the
/// rest that's running with the new time.
struct RestTimeView: View {

    // MARK: - Properties
    let viewModel: RestTimeViewModel

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var contentHeight: CGFloat = 290
    @State private var doneHeight: CGFloat = 76

    /// Large text wraps over many lines, which read better from the left.
    private var isLargeText: Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                WorkoutSheetHeaderView(title: "Rest time", onClose: viewModel.handleCloseTapped)

                VStack(spacing: 16) {
                    RestTimeStepperView(viewModel: viewModel)

                    VStack(alignment: isLargeText ? .leading : .center, spacing: 6) {
                        effect
                            .appFont(.headline)
                            .monospacedDigit()
                            .foregroundStyle(.textPrimary)

                        Text(viewModel.scopeText)
                            .appFont(.body)
                            .foregroundStyle(.textSecondary)
                    }
                    .multilineTextAlignment(isLargeText ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: isLargeText ? .leading : .center)
                }
                .padding(.horizontal, 20)
            }
            .onGeometryChange(for: CGFloat.self) { geometry in
                geometry.size.height
            } action: { newHeight in
                contentHeight = newHeight
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Done", action: viewModel.handleDoneTapped)
                .buttonStyle(ButtonStyles.Filled(minHeight: 60))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier(PhoneWorkoutAccessibilityID.restTimeDone)
                .padding(EdgeInsets(top: 20, leading: 20, bottom: 8, trailing: 20))
                .bottomFadeBackground()
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.size.height
                } action: { newHeight in
                    doneHeight = newHeight
                }
        }
        .presentationDetents([.height(contentHeight + doneHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.appBackground)
    }

    // MARK: - Private Views
    @ViewBuilder
    private var effect: some View {
        if viewModel.isResting {
            RestClockView(
                start: viewModel.restStart,
                isPaused: viewModel.isPaused,
                remaining: viewModel.restRemaining
            ) { remaining in
                Text(viewModel.effectText(remaining: remaining))
                    .accessibilityLabel(viewModel.spokenEffectText(remaining: remaining))
            }
        } else {
            Text("This rest is over")
        }
    }
}

// MARK: - Previews
#Preview {
    var progress = WorkoutProgress(template: .freestyle(), startDate: .now, isFreestyle: true)
    progress.addExercises(SampleHistory.preview.templates[1].exercises)
    _ = progress.logSet(reps: 8, weight: 70, at: .now)
    let viewModel = RestTimeViewModel(
        workout: MockedLiveWorkout(progress: progress),
        setting: FreestyleRestSetting()
    ) {}

    return Color.appBackground
        .sheet(isPresented: .constant(true)) {
            RestTimeView(viewModel: viewModel)
        }
}
