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
/// versions. An older Watch app ignores the keys it doesn't know, and one that's missing reads as `nil`.
struct WatchContext: Equatable {

    // MARK: - Keys
    private enum Keys {
        static let lastTimeSets = "lastTimeSets"
    }

    // MARK: - Properties
    let workouts: [Workout]
    /// `nil` when the iPhone hasn't loaded its history yet.
    let lastTimeSets: LastTimeSets?

    // MARK: - Initializers
    init(workouts: [Workout], lastTimeSets: LastTimeSets?) {
        self.workouts = workouts
        self.lastTimeSets = lastTimeSets
    }

    /// Throws when there are no workouts to read. Extras that can't be read are left out instead: the
    /// workouts matter more.
    init(dictionary: [String: Any]) throws {
        guard case .workoutTemplates(let workouts) = try WatchMessage.fromDictionary(dictionary) else {
            throw WatchMessageError.invalidMessageType
        }
        self.init(workouts: workouts, lastTimeSets: Self.decode(dictionary[Keys.lastTimeSets]))
    }

    // MARK: - Public Methods
    func toDictionary() throws -> [String: Any] {
        var dictionary = try WatchMessage.workoutTemplates(workouts).toDictionary()
        dictionary[Keys.lastTimeSets] = try lastTimeSets.map(JSONEncoder().encode)
        return dictionary
    }

    // MARK: - Private Methods
    private static func decode<Value: Decodable>(_ data: Any?) -> Value? {
        guard let data = data as? Data else { return nil }
        return try? JSONDecoder().decode(Value.self, from: data)
    }
}
