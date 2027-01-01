//
//  WorkoutLibrary.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 25.12.2026.
//

import Foundation
import Combine

// MARK: - WorkoutLibrary
/// What the Watch knows from the iPhone: the workouts to pick from, what was logged last time, and the
/// streak. Finished workouts go back to the iPhone from here, and count towards the streak right away.
@MainActor @Observable
final class WorkoutLibrary {

    // MARK: - Properties
    private(set) var workoutTemplates = [Workout]()
    private(set) var isLoading = false
    private(set) var loadError: Error?
    /// What was logged the last time each exercise was done, as the iPhone last sent it.
    private(set) var lastTimeSets = LastTimeSets.empty
    /// The latest streak's workouts, with the ones the iPhone doesn't know about yet. `nil` until it has sent
    /// its own.
    private(set) var trainingHistory: TrainingHistory?

    @ObservationIgnored private let phoneCommunicator: any PhoneCommunicatorProtocol
    @ObservationIgnored private let recentWorkoutsStore: RecentWorkoutsStore
    @ObservationIgnored private var templatesTask: Task<Void, Never>?
    @ObservationIgnored private var lastTimeSetsTask: Task<Void, Never>?
    @ObservationIgnored private var trainingHistoryTask: Task<Void, Never>?
    @ObservationIgnored private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: WorkoutLibrary.self)
    )

    // MARK: - Initializers
    init(
        phoneCommunicator: any PhoneCommunicatorProtocol = PhoneCommunicator(),
        recentWorkoutsStore: RecentWorkoutsStore = RecentWorkoutsStore()
    ) {
        self.phoneCommunicator = phoneCommunicator
        self.recentWorkoutsStore = recentWorkoutsStore
        subscribeToTemplates()
        subscribeToLastTimeSets()
        subscribeToTrainingHistory()
    }

    // MARK: - Public Methods
    func loadWorkoutTemplates() async {
        isLoading = true
        loadError = nil
        do {
            let templates = try await phoneCommunicator.requestWorkoutTemplates()
            workoutTemplates = templates
        } catch {
            logger.error("Error while loading workouts on watch: \(error.localizedDescription)")
            if workoutTemplates.isEmpty {
                loadError = error
            }
        }
        isLoading = false
    }

    /// The iPhone stops showing it, also if it lost the Watch before the workout ended.
    func workoutDidEnd(startedAt startDate: Date) {
        phoneCommunicator.sendWorkoutEnded(startedAt: startDate)
    }

    // MARK: - Private Methods
    private func subscribeToTemplates() {
        let templates = phoneCommunicator.templatesPublisher.values
        templatesTask = Task { [weak self] in
            for await value in templates {
                self?.workoutTemplates = value
            }
        }
    }

    private func subscribeToLastTimeSets() {
        let lastTimeSets = phoneCommunicator.lastTimeSetsPublisher.values
        lastTimeSetsTask = Task { [weak self] in
            for await value in lastTimeSets {
                self?.lastTimeSets = value
            }
        }
    }

    private func subscribeToTrainingHistory() {
        let histories = phoneCommunicator.trainingHistoryPublisher.values
        trainingHistoryTask = Task { [weak self] in
            for await history in histories {
                guard let self, let history else { continue }
                recentWorkoutsStore.removeAll(where: history.includes)
                trainingHistory = history.adding(recentWorkoutsStore.dates)
            }
        }
    }

    /// Counts the workout towards the streak right away. The iPhone may be out of reach for hours.
    private func addToTrainingHistory(_ session: WorkoutSession) {
        guard let endDate = session.endDate,
              session.performedExercises.contains(where: { !$0.sets.isEmpty }) else { return }
        recentWorkoutsStore.add(endDate)
        trainingHistory = trainingHistory?.adding([endDate])
    }
}

// MARK: - WorkoutSessionDelivering
extension WorkoutLibrary: WorkoutSessionDelivering {

    func deliver(_ session: WorkoutSession) {
        phoneCommunicator.send(workoutSession: session)
        addToTrainingHistory(session)
    }
}

// MARK: - Previews
#if DEBUG
extension WorkoutLibrary {
    static var preview: WorkoutLibrary {
        WorkoutLibrary(phoneCommunicator: MockedPhoneCommunicator())
    }
}
#endif
