//
//  WatchContext.swift
//  WorkoutApp
//
//  Created by Raul Pele on 23.12.2026.
//

import Foundation

// MARK: - WatchContext
/// What the iPhone keeps up to date on the Watch, sent as the application context: the system holds on to
/// the latest one until the Watch can take it.
///
/// It's a `WatchMessage.workoutTemplates` dictionary with extra keys, so the two apps can be from different
/// versions. An older Watch app ignores the keys it doesn't know, and one that's missing reads as `nil`. One
/// from before `WatchPayload` can't read the workouts either, and shows none once it's reopened.
struct WatchContext: Equatable {

    // MARK: - Keys
    private enum Keys {
        static let lastTimeSets = "lastTimeSets"
        static let trainingHistory = "trainingHistory"
        static let startRequest = "startRequest"
    }

    // MARK: - Properties
    let workouts: [Workout]
    /// `nil` when the iPhone hasn't loaded its history yet.
    let lastTimeSets: LastTimeSets?
    /// `nil` in the same case.
    let trainingHistory: TrainingHistory?
    /// Only while the iPhone waits for the Watch to start it.
    let startRequest: WorkoutStartRequest?

    // MARK: - Initializers
    init(
        workouts: [Workout],
        lastTimeSets: LastTimeSets?,
        trainingHistory: TrainingHistory?,
        startRequest: WorkoutStartRequest? = nil
    ) {
        self.workouts = workouts
        self.lastTimeSets = lastTimeSets
        self.trainingHistory = trainingHistory
        self.startRequest = startRequest
    }

    /// Throws when there are no workouts to read. Extras that can't be read are left out instead: the
    /// workouts matter more.
    init(dictionary: [String: Any]) throws {
        guard case .workoutTemplates(let workouts) = try WatchMessage.fromDictionary(dictionary) else {
            throw WatchMessageError.invalidMessageType
        }
        self.init(
            workouts: workouts,
            lastTimeSets: Self.decode(dictionary[Keys.lastTimeSets]),
            trainingHistory: Self.decode(dictionary[Keys.trainingHistory]),
            startRequest: Self.decode(dictionary[Keys.startRequest])
        )
    }

    // MARK: - Public Methods
    func toDictionary() throws -> [String: Any] {
        var dictionary = try WatchMessage.workoutTemplates(workouts).toDictionary()
        dictionary[Keys.lastTimeSets] = try lastTimeSets.map { try WatchPayload.encode($0) }
        dictionary[Keys.trainingHistory] = try trainingHistory.map { try WatchPayload.encode($0) }
        dictionary[Keys.startRequest] = try startRequest.map { try WatchPayload.encode($0) }
        return dictionary
    }

    // MARK: - Private Methods
    private static func decode<Value: Decodable>(_ data: Any?) -> Value? {
        guard let data = data as? Data else { return nil }
        return try? WatchPayload.decode(Value.self, from: data)
    }
}
