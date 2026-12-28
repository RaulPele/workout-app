//
//  DragonHapticScore.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import Foundation

// MARK: - DragonHapticScore
/// What one of the dragon's animations feels like: a rumble that swells and fades under it, with
/// taps on top for the hits. Written in the Rive file's own frames, 60 a second, so every beat can
/// be checked against `ember_dragon`'s keyframes.
struct DragonHapticScore: Equatable, Sendable {

    // MARK: - RumblePoint
    /// How the rumble feels at a frame. It moves in straight lines from one point to the next.
    struct RumblePoint: Equatable, Sendable {
        let frame: Double
        /// 0–1.
        let intensity: Double
        /// 0–1, from a dull thud to a crisp click.
        let sharpness: Double
    }

    // MARK: - Tap
    struct Tap: Equatable, Sendable {
        let frame: Double
        /// 0–1.
        let intensity: Double
        /// 0–1, from a dull thud to a crisp click.
        let sharpness: Double
    }

    // MARK: - Properties
    let rumble: [RumblePoint]
    let taps: [Tap]

    static let framesPerSecond: Double = 60

    // MARK: - Computed Properties
    /// The last frame there's something to feel at.
    var endFrame: Double {
        max(rumble.last?.frame ?? 0, taps.last?.frame ?? 0)
    }

    /// In seconds.
    var duration: TimeInterval {
        endFrame / Self.framesPerSecond
    }

    // MARK: - Initializers
    init(rumble: [RumblePoint] = [], taps: [Tap] = []) {
        self.rumble = rumble
        self.taps = taps
    }

    /// Each point is a frame, an intensity and a sharpness.
    private init(rumble: [(Double, Double, Double)] = [], taps: [(Double, Double, Double)] = []) {
        self.rumble = rumble.map { RumblePoint(frame: $0.0, intensity: $0.1, sharpness: $0.2) }
        self.taps = taps.map { Tap(frame: $0.0, intensity: $0.1, sharpness: $0.2) }
    }

    // MARK: - Private Methods
    /// This one, then `next` from `frame` on, where this one's rumble ends. That last point gives
    /// way to the first of `next`: a curve can't have two at once.
    private func followed(by next: DragonHapticScore, at frame: Double) -> DragonHapticScore {
        DragonHapticScore(
            rumble: rumble.dropLast() + next.rumble.map {
                RumblePoint(frame: $0.frame + frame, intensity: $0.intensity, sharpness: $0.sharpness)
            },
            taps: taps + next.taps.map {
                Tap(frame: $0.frame + frame, intensity: $0.intensity, sharpness: $0.sharpness)
            }
        )
    }
}

// MARK: - Growing
extension DragonHapticScore {

    /// He hatches, evolves, or does both in a row. `nil` when he doesn't grow.
    static func growth(from previous: DragonStage, to stage: DragonStage) -> DragonHapticScore? {
        switch (previous.drawn, stage.drawn) {
        case (.egg, .hatchling): hatch
        case (.hatchling, .young): evolve
        case (.egg, .young): hatch.followed(by: evolve, at: 150)
        default: nil
        }
    }

    /// The egg shakes harder and harder and its lid pops off. He springs up, looks around, and
    /// hops out of the shell.
    private static let hatch = DragonHapticScore(
        rumble: [
            (0, 0.15, 0.1), (16, 0.3, 0.15), (22, 0.2, 0.15), (30, 0.5, 0.25), (39, 0.8, 0.4),
            // The lid is off, and the light with it.
            (45, 1, 0.8), (50, 0.9, 0.6), (62, 0.4, 0.3),
            // Standing in the shell with his eyes shut, then looking around.
            (76, 0.15, 0.1), (96, 0.15, 0.1),
            // Out he hops.
            (108, 0.3, 0.2), (119, 0.5, 0.3), (132, 0.25, 0.1), (150, 0, 0)
        ],
        taps: [
            (4, 0.3, 0.4), (8, 0.35, 0.4), (12, 0.35, 0.4), (16, 0.3, 0.4),
            (27, 0.5, 0.5), (30, 0.6, 0.5), (33, 0.7, 0.6), (36, 0.8, 0.6), (39, 0.7, 0.6),
            (45, 1, 1),
            (69, 0.5, 0.3),
            (119, 0.9, 0.5)
        ]
    )

    /// He trembles while the glow grows around him, it bursts, and he unfolds into the young
    /// dragon and strikes a pose.
    private static let evolve = DragonHapticScore(
        rumble: [
            (0, 0.1, 0.05), (18, 0.3, 0.1), (32, 0.55, 0.25), (44, 0.9, 0.45),
            // The burst.
            (50, 1, 0.7), (60, 0.6, 0.4), (72, 0.35, 0.2),
            // His wings unfurl, and he looks down at himself.
            (84, 0.25, 0.15), (102, 0.15, 0.1),
            // The power pose.
            (112, 0.45, 0.3), (120, 0.6, 0.3), (134, 0.3, 0.1), (150, 0, 0)
        ],
        taps: [
            (21, 0.3, 0.3), (24, 0.3, 0.3), (27, 0.4, 0.4), (30, 0.4, 0.4),
            (33, 0.5, 0.5), (36, 0.6, 0.5), (39, 0.7, 0.6), (42, 0.8, 0.6),
            (50, 1, 0.9),
            (70, 0.4, 0.2),
            (120, 1, 0.5)
        ]
    )
}

// MARK: - Moves
extension DragonHapticScore {

    /// What he does when he's asked to, at his stage.
    static func move(_ move: DragonReaction.Move, at stage: DragonStage) -> DragonHapticScore {
        let isEgg = stage == .egg
        return switch move {
        case .flex: isEgg ? eggHop : flex
        case .fireball: isEgg ? eggDoubleHop : fireball
        case .flight: isEgg ? eggJump : (stage == .hatchling ? jump : flight)
        }
    }

    /// He wobbles under a finger, the same at every stage.
    static let poke = DragonHapticScore(taps: [(4, 0.6, 0.5), (14, 0.35, 0.4), (22, 0.2, 0.3)])

    /// A small hop into a flex.
    private static let flex = DragonHapticScore(taps: [(8, 0.4, 0.5), (22, 0.7, 0.4)])

    /// He breathes in, roars fire for most of a second, and hops for joy.
    private static let fireball = DragonHapticScore(
        rumble: [
            (0, 0, 0), (14, 0.15, 0.05), (30, 0.4, 0.1),
            (37, 1, 0.5), (54, 0.9, 0.4), (64, 0.75, 0.35), (74, 0.9, 0.4), (84, 0.75, 0.3),
            (98, 0.1, 0.1), (112, 0.1, 0.1), (124, 0.4, 0.2), (138, 0, 0)
        ],
        taps: [(35, 1, 0.7), (124, 0.8, 0.4)]
    )

    /// The hatchling's big jump, up in the air and down into a flex.
    private static let jump = DragonHapticScore(
        rumble: [
            (0, 0, 0), (14, 0.35, 0.1), (24, 0.6, 0.3), (36, 0.3, 0.2), (60, 0.25, 0.2),
            (74, 0.7, 0.3), (92, 0.35, 0.1), (130, 0.15, 0.05), (160, 0, 0)
        ],
        taps: [(16, 0.6, 0.6), (75, 1, 0.5)]
    )

    /// The young dragon takes off, beats his wings at the top, and lands.
    private static let flight = DragonHapticScore(
        rumble: [
            (0, 0, 0), (14, 0.35, 0.1), (24, 0.6, 0.3), (36, 0.3, 0.2), (86, 0.25, 0.2),
            (100, 0.7, 0.3), (118, 0.35, 0.1), (145, 0.15, 0.05), (170, 0, 0)
        ],
        taps: [
            // Each beat of his wings.
            (19, 0.7, 0.5), (29, 0.6, 0.4), (40, 0.5, 0.4), (52, 0.45, 0.4),
            (64, 0.45, 0.4), (76, 0.45, 0.4), (88, 0.4, 0.4),
            (100, 1, 0.5)
        ]
    )

    /// The egg hops, and his lid jiggles.
    private static let eggHop = DragonHapticScore(
        taps: [(7, 0.3, 0.4), (24, 0.7, 0.4), (30, 0.3, 0.7), (37, 0.2, 0.7)]
    )

    /// Two hops with the lid popping up on the second, then a wobble.
    private static let eggDoubleHop = DragonHapticScore(
        taps: [
            (22, 0.6, 0.4), (42, 0.4, 0.8), (54, 0.9, 0.4),
            (62, 0.4, 0.4), (70, 0.35, 0.4), (78, 0.25, 0.3), (86, 0.15, 0.3)
        ]
    )

    /// One big jump, with the lid open at the top.
    private static let eggJump = DragonHapticScore(
        rumble: [
            (0, 0, 0), (12, 0.35, 0.1), (24, 0.5, 0.3), (38, 0.25, 0.2), (56, 0.2, 0.2),
            (65, 0.7, 0.3), (90, 0.2, 0.1), (110, 0, 0)
        ],
        taps: [(14, 0.5, 0.5), (38, 0.4, 0.8), (65, 1, 0.5), (74, 0.4, 0.6), (82, 0.25, 0.5)]
    )
}
