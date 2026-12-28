//
//  DragonHapticPlayer.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import CoreHaptics
import Foundation

// MARK: - DragonHapticPlayer
/// Plays a `DragonHapticScore` on the phone's Taptic Engine. Does nothing on a device without one.
/// It never touches audio, so music keeps playing. A failure is only logged: nobody misses more
/// than a vibration.
@MainActor
final class DragonHapticPlayer {

    // MARK: - Properties
    private var engine: CHHapticEngine?
    /// The rumble and the taps of what's playing.
    private var players: [any CHHapticPatternPlayer] = []
    private var end: ContinuousClock.Instant = .now

    private static let supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private static let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "DragonHapticPlayer"
    )

    // MARK: - Computed Properties
    var isPlaying: Bool {
        !players.isEmpty && end > .now
    }

    // MARK: - Public Methods
    /// Wakes the engine up ahead of time, so the first beat isn't late.
    func prepare() {
        guard Self.supportsHaptics else { return }
        do {
            _ = try runningEngine()
        } catch {
            Self.logger.error("Failed to start the haptic engine: \(error.localizedDescription)")
        }
    }

    /// Plays it from the start, in place of whatever was playing.
    func play(_ score: DragonHapticScore) {
        guard Self.supportsHaptics else { return }
        stop()
        do {
            let engine = try runningEngine()
            let players = try score.patterns().map { try engine.makePlayer(with: $0) }
            // The same moment for both, or the taps would drift from the rumble.
            let start = engine.currentTime
            for player in players {
                try player.start(atTime: start)
            }
            self.players = players
            end = .now + .seconds(score.duration)
        } catch {
            Self.logger.error("Failed to play a haptic: \(error.localizedDescription)")
        }
    }

    func stop() {
        guard isPlaying else { return }
        for player in players {
            // It may have just stopped by itself, e.g. with the app going to the background.
            try? player.stop(atTime: CHHapticTimeImmediate)
        }
        players = []
    }

    // MARK: - Private Methods
    /// The system stops the engine when the app leaves the screen or after a while without use, so
    /// it's started again every time. That costs nothing while it's running.
    private func runningEngine() throws -> CHHapticEngine {
        let engine = try self.engine ?? makeEngine()
        self.engine = engine
        try engine.start()
        return engine
    }

    private func makeEngine() throws -> CHHapticEngine {
        let engine = try CHHapticEngine()
        engine.playsHapticsOnly = true
        engine.isAutoShutdownEnabled = true
        // The haptic server restarted, so this engine is no good any more: the next one is new.
        engine.resetHandler = { [weak self] in
            Task { @MainActor in
                self?.engine = nil
                self?.players = []
            }
        }
        return engine
    }
}

// MARK: - Patterns
extension DragonHapticScore {

    /// The rumble and the taps apart: the rumble's curves would dim the taps in the same pattern.
    func patterns() throws -> [CHHapticPattern] {
        try [rumblePattern(), tapPattern()].compactMap(\.self)
    }

    // MARK: - Private Methods
    /// One long event at full strength, shaped by two curves.
    private func rumblePattern() throws -> CHHapticPattern? {
        guard let first = rumble.first, let last = rumble.last else { return nil }
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0)
            ],
            relativeTime: Self.time(first.frame),
            duration: Self.time(last.frame - first.frame)
        )
        return try CHHapticPattern(
            events: [event],
            parameterCurves: curves(for: .hapticIntensityControl, value: \.intensity)
                + curves(for: .hapticSharpnessControl, value: \.sharpness)
        )
    }

    private func tapPattern() throws -> CHHapticPattern? {
        guard !taps.isEmpty else { return nil }
        let events = taps.map { tap in
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(tap.intensity)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: Float(tap.sharpness))
                ],
                relativeTime: Self.time(tap.frame)
            )
        }
        return try CHHapticPattern(events: events, parameters: [])
    }

    /// A curve takes 16 points at most, so a longer one is split, each starting where the one
    /// before it ends.
    private func curves(
        for parameter: CHHapticDynamicParameter.ID,
        value: KeyPath<RumblePoint, Double>
    ) -> [CHHapticParameterCurve] {
        let longest = 16
        return stride(from: 0, to: max(1, rumble.count - 1), by: longest - 1).map { start in
            let points = rumble[start..<min(start + longest, rumble.count)]
            let startTime = Self.time(points.first?.frame ?? 0)
            return CHHapticParameterCurve(
                parameterID: parameter,
                controlPoints: points.map {
                    CHHapticParameterCurve.ControlPoint(
                        relativeTime: Self.time($0.frame) - startTime,
                        value: Float($0[keyPath: value])
                    )
                },
                relativeTime: startTime
            )
        }
    }

    private static func time(_ frame: Double) -> TimeInterval {
        frame / framesPerSecond
    }
}
