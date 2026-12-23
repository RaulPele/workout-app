//
//  RecentWorkoutsStore.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 23.12.2026.
//

import Foundation

// MARK: - RecentWorkoutsStore
/// When the workouts ended that the iPhone hasn't counted yet. Kept across launches, because the iPhone can
/// be out of reach for a whole session at the gym.
struct RecentWorkoutsStore {

    // MARK: - Properties
    private static let key = "recentWorkoutDates"
    private let defaults: UserDefaults

    var dates: [Date] {
        defaults.array(forKey: Self.key) as? [Date] ?? []
    }

    // MARK: - Initializers
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Public Methods
    func add(_ date: Date) {
        defaults.set(dates + [date], forKey: Self.key)
    }

    func removeAll(where isKnown: (Date) -> Bool) {
        let dates = dates
        let remaining = dates.filter { !isKnown($0) }
        guard remaining.count < dates.count else { return }
        defaults.set(remaining, forKey: Self.key)
    }
}
