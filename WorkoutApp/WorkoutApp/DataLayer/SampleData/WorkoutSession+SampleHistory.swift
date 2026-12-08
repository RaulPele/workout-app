//
//  WorkoutSession+SampleHistory.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - Mocked History
extension WorkoutSession {

    /// Twelve weeks of sample sessions ending today, newest first, from `SampleHistory.preview`:
    /// for previews and the mocked repositories. Includes sessions without heart rate or calories,
    /// one stopped short, PRs and a bodyweight exercise.
    static var mockedHistory: [WorkoutSession] {
        SampleHistory.preview.sessions.reversed()
    }

    /// A session the watch couldn't save health data for: no heart rate or calories.
    static var mockedWithoutHealthData: WorkoutSession {
        mockedHistory.first { $0.averageHeartRate == nil } ?? mocked1
    }
}
