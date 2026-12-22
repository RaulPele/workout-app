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
                WorkoutsLoadingView()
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
        .alert(
            "Unfinished Workout",
            isPresented: interruptedWorkoutBinding,
            presenting: workoutManager.interruptedProgress
        ) { interrupted in
            Button("Resume") {
                workoutManager.resumeInterruptedWorkout(interrupted)
            }
            Button("Discard", role: .destructive) {
                workoutManager.discardInterruptedWorkout()
            }
        } message: { interrupted in
            Text("\(interrupted.template.name) has \(interrupted.loggedSetCount) logged sets from before the app closed.")
        }
    }

    // MARK: - Private Properties
    private var interruptedWorkoutBinding: Binding<Bool> {
        Binding(
            get: { workoutManager.interruptedProgress != nil },
            set: { isPresented in
                if !isPresented {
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
