//
//  MockedHeartRateProvider.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - MockedHeartRateProvider
/// A generated curve for any session with an average heart rate (`SampleHeartRateCurve`), and
/// nothing for sessions without one.
struct MockedHeartRateProvider: HeartRateProvider {

    func heartRate(for session: WorkoutSession) async throws -> [HeartRateSample] {
        SampleHeartRateCurve.samples(for: session)
    }
}
