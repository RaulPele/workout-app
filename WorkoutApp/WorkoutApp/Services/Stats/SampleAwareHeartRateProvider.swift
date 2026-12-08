//
//  SampleAwareHeartRateProvider.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Foundation

// MARK: - SampleAwareHeartRateProvider
/// DEBUG builds' heart-rate provider: a generated curve for sessions the developer screen created
/// (they're not in Apple Health), and `base`, HealthKit, for every real session.
struct SampleAwareHeartRateProvider: HeartRateProvider {

    // MARK: - Properties
    let base: any HeartRateProvider
    var sampleStore: SampleDataStore = .shared

    // MARK: - HeartRateProvider
    func heartRate(for session: WorkoutSession) async throws -> [HeartRateSample] {
        if await sampleStore.containsSession(withID: session.id) {
            return SampleHeartRateCurve.samples(for: session)
        }
        return try await base.heartRate(for: session)
    }
}
#endif
