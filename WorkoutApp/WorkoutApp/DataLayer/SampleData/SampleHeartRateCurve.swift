//
//  SampleHeartRateCurve.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SampleHeartRateCurve
/// A made-up heart-rate trace for a sample session: a warm-up climb, peaks on sets and dips on
/// rests, and a cool-down, averaging the session's `averageHeartRate`. The same session always
/// gets the same curve. Never comes from or goes to Apple Health.
enum SampleHeartRateCurve {

    /// One sample per minute, or none when the session has no average heart rate or dates.
    static func samples(for session: WorkoutSession) -> [HeartRateSample] {
        guard let average = session.averageHeartRate.map(Double.init),
              let interval = session.activeInterval else {
            return []
        }

        let minutes = max(1, Int(interval.duration / 60))
        var rng = SeededRandomNumberGenerator(seed: session.id.seed)

        // Work, early rest and late rest, repeating: roughly a set every three minutes.
        let wave: [Double] = [13, 2, -9]
        var levels = (0..<minutes).map { minute -> Double in
            let warmUp = min(1, Double(minute) / 6)
            let coolDown = minute >= minutes - 3 ? Double(minute - (minutes - 3) + 1) * 6 : 0
            let swing = wave[minute % wave.count] * warmUp
            return average + swing - 26 * (1 - warmUp) - coolDown + Double.random(in: -3...3, using: &rng)
        }

        // Shift the whole curve so it averages what the session recorded.
        let offset = average - levels.reduce(0, +) / Double(levels.count)
        levels = levels.map { $0 + offset }

        return levels.enumerated().map { minute, level in
            let isWork = minute % wave.count == 0
            let low = level - Double.random(in: 3...7, using: &rng)
            let high = level + (isWork ? Double.random(in: 6...12, using: &rng) : Double.random(in: 2...5, using: &rng))
            return HeartRateSample(
                date: interval.start.addingTimeInterval(Double(minute) * 60),
                average: clamped(level.rounded()),
                minimum: clamped(low.rounded()),
                maximum: clamped(high.rounded())
            )
        }
    }

    // MARK: - Private Methods
    private static func clamped(_ bpm: Double) -> Double {
        min(200, max(55, bpm))
    }
}
