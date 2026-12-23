//
//  WorkoutsListView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI
import WatchKit

struct WorkoutsListView: View {

    // MARK: - Properties
    @Environment(WorkoutManager.self) private var workoutManager
    @Environment(\.scenePhase) private var scenePhase
    /// Decides what today is, so a streak that ends at midnight goes away.
    @State private var now = Date.now

    private var streakText: String? {
        guard !WKInterfaceDevice.current().hasSmallScreen,
              let streak = workoutManager.trainingHistory?.streak(now: now).current else { return nil }
        return "\(streak.length.formatted())-day streak"
    }

    /// The egg waits for a first workout. Without workouts but with a history, he has hatched already.
    private var isWaitingToHatch: Bool {
        (workoutManager.trainingHistory?.stage ?? .egg) == .egg
    }

    // MARK: - Body
    var body: some View {
        Group {
            if !workoutManager.workoutTemplates.isEmpty {
                ScrollView {
                    VStack {
                        if let streakText {
                            StreakLineView(text: streakText, accessibilityID: WatchAccessibilityID.Workouts.streak)
                        }

                        ForEach(workoutManager.workoutTemplates) { workout in
                            WorkoutCardView(workout: workout)
                                .scrollFocusEffect()
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if workoutManager.isLoading {
                LoadingMessageView(message: "Loading workouts", accessibilityID: WatchAccessibilityID.Workouts.loading)
            } else if workoutManager.loadError != nil {
                StatusMessageView(
                    systemImage: "iphone.slash",
                    title: "Unable to load",
                    message: "Check that your iPhone is nearby.",
                    accessibilityID: WatchAccessibilityID.Workouts.loadError
                ) {
                    Button("Retry") {
                        Task { await workoutManager.loadWorkoutTemplates() }
                    }
                    .buttonStyle(.primaryAction)
                    .accessibilityIdentifier(WatchAccessibilityID.Workouts.retry)
                }
            } else {
                StatusMessageView(
                    systemImage: "dumbbell.fill",
                    imageName: isWaitingToHatch ? "Dragon/egg" : nil,
                    title: "No workouts yet",
                    message: "Create one on your iPhone and it shows up here.",
                    accessibilityID: WatchAccessibilityID.Workouts.empty
                )
            }
        }
        .navigationTitle("Workouts")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: scenePhase) {
            now = .now
        }
        .onChange(of: workoutManager.trainingHistory) {
            now = .now
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            now = .now
        }
        .task {
            await workoutManager.loadWorkoutTemplates()
        }
        .sheet(item: interruptedWorkoutBinding) { interrupted in
            UnfinishedWorkoutView(
                progress: interrupted,
                onResume: { workoutManager.resumeInterruptedWorkout(interrupted) },
                onDiscard: workoutManager.discardInterruptedWorkout
            )
        }
    }

    // MARK: - Private Properties
    /// Closing the sheet any other way than with its buttons keeps the sets, so they're offered again
    /// next launch.
    private var interruptedWorkoutBinding: Binding<WorkoutProgress?> {
        Binding(
            get: { workoutManager.interruptedProgress },
            set: { interrupted in
                if interrupted == nil {
                    workoutManager.dismissInterruptedWorkoutPrompt()
                }
            }
        )
    }
}

// MARK: - Previews
#if DEBUG
#Preview("With Templates") {
    NavigationStack {
        WorkoutsListView()
            .environment(
                WorkoutManager(
                    phoneCommunicator: MockedPhoneCommunicator(),
                    progressStore: InMemoryWorkoutProgressStore()
                )
            )
    }
}
#endif
