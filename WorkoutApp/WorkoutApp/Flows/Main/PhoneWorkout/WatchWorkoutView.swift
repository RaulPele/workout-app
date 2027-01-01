//
//  WatchWorkoutView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchWorkoutView
/// The workout running on the Watch, full screen: the same steps as one on this iPhone. What's done here is up to
/// the Watch, so it only shows once the Watch has done it.
struct WatchWorkoutView: View {

    // MARK: - Properties
    @Bindable var viewModel: PhoneWorkoutViewModel

    @FocusState private var focusedField: LogField?
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    /// Less height than this for the step, and the number fields and countdown get smaller.
    private static let compactHeight: CGFloat = 440

    /// What comes before the step leaves its room to the fields while the number pad is up.
    private var isTyping: Bool {
        focusedField != nil
    }

    /// A sideways iPhone has no height for these and a notice.
    private var showsMetrics: Bool {
        !isTyping && (verticalSizeClass != .compact || viewModel.watchNotice == nil)
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                PhoneWorkoutHeaderView(viewModel: viewModel)

                if let lastUpdate = viewModel.lostSince {
                    WatchLostCardView(lastUpdate: lastUpdate)
                } else if !isTyping || verticalSizeClass != .compact {
                    WorkoutSetsProgressView(
                        loggedSetCount: viewModel.loggedSetCount,
                        totalSetCount: viewModel.totalSetCount,
                        isOnWatch: true
                    )
                    if showsMetrics {
                        WatchMetricsView(heartRate: viewModel.heartRate, activeEnergy: viewModel.activeEnergy)
                    }
                }
            }
            .padding(.horizontal, 20)

            GeometryReader { geometry in
                ScrollView {
                    step(height: geometry.size.height)
                        .padding(.horizontal, 20)
                        .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }

            VStack(spacing: 10) {
                // The set has its own place for it, above the numbers.
                if let notice = viewModel.watchNotice,
                   viewModel.isPaused || viewModel.isResting || viewModel.needsExercise {
                    WatchNoticeCardView(notice: notice)
                }

                PhoneWorkoutActionsView(viewModel: viewModel, isTyping: isTyping) {
                    focusedField = nil
                    viewModel.handleLogSetTapped()
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
        .background(Color.appBackground)
        .animation(.snappy, value: focusedField)
        .animation(.snappy, value: viewModel.currentStep)
        .animation(.snappy, value: viewModel.lostSince)
        .animation(.snappy, value: viewModel.watchNotice)
        .onChange(of: viewModel.currentStep, initial: true) { _, _ in
            focusedField = nil
            viewModel.stepDidChange()
        }
        .onChange(of: viewModel.canControl) { _, canControl in
            if !canControl {
                focusedField = nil
            }
        }
        .onChange(of: viewModel.loggedSetCount) { _, _ in
            viewModel.loggedSetCountDidChange()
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
    private func step(height: CGFloat) -> some View {
        let isCompact = height < Self.compactHeight

        return Group {
            if viewModel.isPaused {
                PhonePausedView(viewModel: viewModel)
            } else if viewModel.isResting {
                PhoneRestView(viewModel: viewModel, isCompact: isCompact)
            } else if viewModel.needsExercise {
                FreestyleBetweenView(viewModel: viewModel)
            } else {
                PhoneSetView(viewModel: viewModel, focus: $focusedField, isCompact: isCompact, availableHeight: height)
            }
        }
        .transition(.opacity)
        .opacity(viewModel.lostSince == nil ? 1 : 0.55)
    }
}

// MARK: - Previews
private struct WatchWorkoutPreview: View {
    static let set = WorkoutSetID(exerciseID: UUID(), number: 2)

    @State private var viewModel: PhoneWorkoutViewModel

    init(
        connection: WatchConnection = .connected,
        isFreestyle: Bool = false,
        isPaused: Bool = false,
        heartRate: Int? = 128,
        request: WatchRequestState? = nil,
        prepare: (inout WorkoutProgress) -> Void = { _ in }
    ) {
        let template = isFreestyle ? .freestyle() : SampleHistory.preview.templates[0]
        var progress = WorkoutProgress(template: template, startDate: .now, isFreestyle: isFreestyle)
        prepare(&progress)
        self._viewModel = State(wrappedValue: PhoneWorkoutViewModel(
            workout: MockedLiveWorkout(
                progress: progress,
                isPaused: isPaused,
                heartRate: heartRate,
                activeEnergy: 46,
                watchConnection: connection,
                watchRequest: request
            ),
            template: template,
            isFreestyle: isFreestyle,
            statsService: MockedWorkoutStatsService(sessions: SampleHistory.preview.sessions),
            onMinimize: {}
        ))
    }

    var body: some View {
        WatchWorkoutView(viewModel: viewModel)
    }
}

#Preview("Set") {
    WatchWorkoutPreview { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("Rest, no heart rate") {
    WatchWorkoutPreview(heartRate: nil) { progress in
        _ = progress.logSet(reps: 6, weight: 80, at: .now)
    }
}

#Preview("Paused") {
    WatchWorkoutPreview(isPaused: true)
}

#Preview("Connection lost") {
    WatchWorkoutPreview(connection: .lost(lastUpdate: .now), heartRate: nil) { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("Freestyle, just started") {
    WatchWorkoutPreview(isFreestyle: true)
}

#Preview("Freestyle, rest") {
    WatchWorkoutPreview(isFreestyle: true) { progress in
        progress.addExercises(SampleHistory.preview.templates[1].exercises)
        _ = progress.logSet(reps: 8, weight: 70, at: .now)
    }
}

#Preview("Freestyle, exercises not added") {
    WatchWorkoutPreview(
        isFreestyle: true,
        request: .noAnswer(.addExercises([SampleHistory.preview.templates[1].exercises[0]]))
    )
}

#Preview("Sending a set") {
    WatchWorkoutPreview(request: .sending(.logSet(WatchWorkoutPreview.set, reps: 6, weight: 80))) { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("No answer to a set") {
    WatchWorkoutPreview(request: .noAnswer(.logSet(WatchWorkoutPreview.set, reps: 6, weight: 80))) { progress in
        _ = progress.logSet(reps: 6, weight: 77.5, at: .now)
        progress.finishRest(at: .now)
    }
}

#Preview("No answer to Skip") {
    WatchWorkoutPreview(request: .noAnswer(.skipRest(before: WatchWorkoutPreview.set))) { progress in
        _ = progress.logSet(reps: 6, weight: 80, at: .now)
    }
}
