//
//  WorkoutsFlowCoordinator.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 02.03.2026.
//

import SwiftUI

struct WorkoutsFlowCoordinator: View {

    // MARK: - Properties
    @State private var navigationManager = NavigationManager()
    @Environment(WorkoutManager.self) private var workoutManager
    @Environment(WorkoutLibrary.self) private var workoutLibrary

    // MARK: - Body
    var body: some View {
        NavigationStack(path: $navigationManager.path) {
            WorkoutsListView()
                .navigationDestination(for: WatchWorkoutSessionRoute.self) { route in
                    ActiveWorkoutView(
                        template: route.workoutTemplate,
                        workoutManager: workoutManager,
                        workoutLibrary: workoutLibrary
                    )
                }
        }
        .onChange(of: workoutManager.progress?.template.id, initial: true) { _, templateID in
            syncNavigation(withActiveTemplateID: templateID)
        }
    }

    // MARK: - Private Methods
    /// Pops back to the list when the workout is reset, and shows the active workout
    /// when one appears without a navigation push (e.g. after crash recovery).
    ///
    /// Neither is animated. An animated push gives the workout's pages no safe area, so they sit under the
    /// clock. An animated pop while the summary closes gets stuck halfway, on an empty screen.
    private func syncNavigation(withActiveTemplateID templateID: Workout.ID?) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            if templateID == nil {
                navigationManager.popToRoot()
            } else if navigationManager.path.isEmpty, let template = workoutManager.progress?.template {
                navigationManager.push(WatchWorkoutSessionRoute(workoutTemplate: template))
            }
        }
    }
}
