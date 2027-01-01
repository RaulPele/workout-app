//
//  WorkoutPreferencesStore.swift
//  WorkoutApp
//
//  Created by Raul Pele on 29.12.2026.
//

import Foundation

// MARK: - Protocol
/// Keeps `WorkoutPreferences` between launches, on this iPhone only.
protocol WorkoutPreferencesStoreProtocol: AnyObject {
    var preferences: WorkoutPreferences { get set }
}

// MARK: - Live Implementation
final class WorkoutPreferencesStore: WorkoutPreferencesStoreProtocol {

    // MARK: - Properties
    private static let key = "workoutPreferences"

    private let defaults: UserDefaults

    var preferences: WorkoutPreferences {
        get {
            defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(WorkoutPreferences.self, from: $0) }
                ?? WorkoutPreferences()
        }
        set {
            defaults.set(try? JSONEncoder().encode(newValue), forKey: Self.key)
        }
    }

    // MARK: - Initializers
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }
}

// MARK: - Mocked Implementation
final class MockedWorkoutPreferencesStore: WorkoutPreferencesStoreProtocol {
    var preferences: WorkoutPreferences

    init(preferences: WorkoutPreferences = WorkoutPreferences()) {
        self.preferences = preferences
    }
}
