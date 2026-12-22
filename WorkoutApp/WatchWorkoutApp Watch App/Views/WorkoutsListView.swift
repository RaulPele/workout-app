//
//  WorkoutsListView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import SwiftUI

struct WorkoutsListView: View {

    // MARK: - Properties
    @Environment(WorkoutManager.self) private var workoutManager

    // MARK: - Body
    var body: some View {
        Group {
            if !workoutManager.workoutTemplates.isEmpty {
                ScrollView {
                    VStack {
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
                    title: "No workouts yet",
                    message: "Create one on your iPhone and it shows up here.",
                    accessibilityID: WatchAccessibilityID.Workouts.empty
                )
            }
        }
        .navigationTitle("Workouts")
        .navigationBarTitleDisplayMode(.inline)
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
