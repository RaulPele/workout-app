//
//  PhoneWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import SwiftUI

// MARK: - PhoneWorkoutView
/// The workout running on the iPhone, full screen: the set to do, the rest after it, or paused. Also what it
/// says when it couldn't start or couldn't be saved.
struct PhoneWorkoutView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel
    /// The workout is over, and what the screen said about it was read.
    let onDone: () -> Void

    @FocusState private var focusedField: LogField?
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    /// Less height than this for the step, and its number fields and countdown get smaller.
    private static let compactHeight: CGFloat = 480

    // MARK: - Body
    var body: some View {
        Group {
            switch viewModel.screen {
            case .workout:
                workout
            case .saving:
                ProgressView("Saving…")
                    .tint(.textSecondary)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failedToStart(let message):
                PhoneWorkoutFailedView(
                    title: "Couldn't start",
                    message: message,
                    actionTitle: "Retry",
                    onAction: viewModel.handleRetryTapped,
                    onBack: viewModel.handleBackTapped
                )
            case .saveFailed:
                PhoneWorkoutFailedView(
                    title: "Not saved to Health",
                    message: viewModel.saveFailedMessage,
                    actionTitle: "Done",
                    onAction: onDone
                )
            }
        }
        .background(Color.appBackground)
        .onChange(of: viewModel.currentStep, initial: true) { _, _ in
            focusedField = nil
            viewModel.stepDidChange()
        }
        .appBottomSheet(isPresented: $viewModel.isShowingExercises, detents: [.large]) {
            WorkoutExercisesView(viewModel: viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.isAddingExercises) {
            FreestyleExercisePickerView(viewModel: viewModel)
        }
        .sheet(item: $viewModel.restTimePicker) { restTimeViewModel in
            RestTimeView(viewModel: restTimeViewModel)
        }
        .sheet(item: $viewModel.endQuestion, onDismiss: viewModel.endQuestionDidClose) { question in
            SaveWorkoutQuestionView(question: question, onAnswer: viewModel.handleEndAnswer)
        }
        .sensoryFeedback(.success, trigger: viewModel.loggedSetHaptic)
    }

    // MARK: - Private Views
    private var workout: some View {
        VStack(spacing: 14) {
            VStack(spacing: 14) {
                PhoneWorkoutHeaderView(viewModel: viewModel)

                // Leaves its room to the fields while the number pad is up on a sideways iPhone.
                if !viewModel.needsExercise, focusedField == nil || verticalSizeClass != .compact {
                    WorkoutSetsProgressView(
                        loggedSetCount: viewModel.loggedSetCount,
                        totalSetCount: viewModel.totalSetCount,
                        heartRate: viewModel.heartRate
                    )
                }
            }
            .padding(.horizontal, 20)

            // Fills the screen when it fits, and scrolls when it doesn't.
            GeometryReader { geometry in
                ScrollView {
                    step(isCompact: geometry.size.height < Self.compactHeight)
                        .padding(.horizontal, 20)
                        .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }

            PhoneWorkoutActionsView(viewModel: viewModel, isTyping: focusedField != nil) {
                focusedField = nil
                viewModel.handleLogSetTapped()
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
        .padding(.bottom, 8)
        .animation(.snappy, value: focusedField)
        .animation(.snappy, value: viewModel.currentStep)
    }

    @ViewBuilder
    private func step(isCompact: Bool) -> some View {
        if viewModel.isPaused {
            PhonePausedView(viewModel: viewModel)
                .transition(.opacity)
        } else if viewModel.isResting {
            PhoneRestView(viewModel: viewModel, isCompact: isCompact)
                .transition(.opacity)
        } else if viewModel.needsExercise {
            FreestyleBetweenView(viewModel: viewModel)
                .transition(.opacity)
        } else {
            PhoneSetView(viewModel: viewModel, focus: $focusedField, isCompact: isCompact)
                .transition(.opacity)
        }
    }
}

// MARK: - Previews
private struct PhoneWorkoutPreview: View {
    @State private var viewModel: PhoneWorkoutViewModel

    init(
        isFreestyle: Bool = false,
        lifecycle: WorkoutLifecycle? = nil,
        isPaused: Bool = false,
        heartRate: Int? = nil,
        sessions: [WorkoutSession] = SampleHistory.preview.sessions,
        prepare: (inout WorkoutProgress) -> Void = { _ in }
    ) {
        let template = isFreestyle ? .freestyle() : SampleHistory.preview.templates[0]
        var progress = WorkoutProgress(template: template, startDate: .now, isFreestyle: isFreestyle)
        prepare(&progress)
        self._viewModel = State(wrappedValue: PhoneWorkoutViewModel(
            workout: MockedLiveWorkout(
                progress: progress,
                lifecycle: lifecycle,
                isPaused: isPaused,
                heartRate: heartRate
            ),
            template: template,
            isFreestyle: isFreestyle,
            statsService: MockedWorkoutStatsService(sessions: sessions),
            onMinimize: {}
        ))
    }

    var body: some View {
        PhoneWorkoutView(viewModel: viewModel) {}
    }
}

#Preview("Set") {
    PhoneWorkoutPreview { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("New exercise, with heart rate") {
    PhoneWorkoutPreview(heartRate: 128, sessions: [])
}

#Preview("Rest") {
    PhoneWorkoutPreview { progress in
        _ = progress.logSet(reps: 6, weight: 80, at: .now)
    }
}

#Preview("Paused") {
    PhoneWorkoutPreview(isPaused: true)
}

#Preview("Couldn't start") {
    PhoneWorkoutPreview(lifecycle: .failedToStart(message: "Check that Health access is allowed for this app, then try again."))
}

#Preview("Not saved to Health") {
    PhoneWorkoutPreview(lifecycle: .saveFailed(message: "")) { progress in
        _ = progress.logSet(reps: 6, weight: 80, at: .now)
    }
}

#Preview("Freestyle, just started") {
    PhoneWorkoutPreview(isFreestyle: true)
}

#Preview("Freestyle, set") {
    PhoneWorkoutPreview(isFreestyle: true) { progress in
        progress.addExercises(SampleHistory.preview.templates[1].exercises)
        _ = progress.logSet(reps: 8, weight: 70, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("Freestyle, rest") {
    PhoneWorkoutPreview(isFreestyle: true) { progress in
        progress.addExercises(SampleHistory.preview.templates[1].exercises)
        _ = progress.logSet(reps: 8, weight: 70, at: .now)
    }
}

#Preview("Freestyle, between exercises") {
    PhoneWorkoutPreview(isFreestyle: true) { progress in
        progress.addExercises([SampleHistory.preview.templates[1].exercises[0]])
        _ = progress.logSet(reps: 8, weight: 70, at: .now)
        progress.moveToNextExercise(at: .now)
    }
}
