//
//  HealthKitHeartRateProvider.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation
import HealthKit

// MARK: - HealthKitHeartRateProvider
/// Reads Apple Health's heart-rate samples between a session's start and end, averaged per
/// minute. Heart rate is already in the app's read permissions (`HealthKitManager` builds the
/// session average from it), so this never asks for access; without it the result is empty.
/// It only reads.
final class HealthKitHeartRateProvider: HeartRateProvider {

    // MARK: - Properties
    private let healthStore: HKHealthStore
    private let unit = HKUnit.count().unitDivided(by: .minute())

    // MARK: - Initializers
    init(healthStore: HKHealthStore = HKHealthStore()) {
        self.healthStore = healthStore
    }

    // MARK: - HeartRateProvider
    func heartRate(for session: WorkoutSession) async throws -> [HeartRateSample] {
        guard HKHealthStore.isHealthDataAvailable(), let interval = session.activeInterval else { return [] }

        let predicate = HKQuery.predicateForSamples(withStart: interval.start, end: interval.end, options: .strictStartDate)
        let query = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: HKQuantityType(.heartRate), predicate: predicate),
            options: [.discreteAverage, .discreteMin, .discreteMax],
            anchorDate: interval.start,
            intervalComponents: DateComponents(minute: 1)
        )
        let collection = try await query.result(for: healthStore)

        let unit = unit
        var samples: [HeartRateSample] = []
        collection.enumerateStatistics(from: interval.start, to: interval.end) { statistics, _ in
            guard let average = statistics.averageQuantity()?.doubleValue(for: unit) else { return }
            samples.append(HeartRateSample(
                date: statistics.startDate,
                average: average,
                minimum: statistics.minimumQuantity()?.doubleValue(for: unit) ?? average,
                maximum: statistics.maximumQuantity()?.doubleValue(for: unit) ?? average
            ))
        }
        return samples
    }
}
