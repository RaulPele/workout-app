//
//  DragonAnimation.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation
import Observation
import RiveRuntime

// MARK: - DragonAnimation
/// One dragon on screen: his own copy of the Rive file's artboard, and the values that drive it.
@MainActor
@Observable
final class DragonAnimation {

    // MARK: - Properties
    /// `nil` until he's ready to draw.
    private(set) var rive: Rive?
    /// The file couldn't be loaded, so a still image has to do.
    private(set) var didFail = false

    @ObservationIgnored private var instance: ViewModelInstance?
    @ObservationIgnored private var isLoading = false

    private static let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "DragonAnimation"
    )

    // MARK: - Public Methods
    /// Gets him ready, once. Everything about `dragon` is set before the first frame: his stage
    /// above all, or he'd hatch again every time he appears.
    func load(_ dragon: Dragon) async {
        guard rive == nil, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let file = try await DragonFile.live.load()
            let artboard = try await file.createArtboard("Dragon")
            let stateMachine = try await artboard.createStateMachine("Main")
            let instance = try await file.createViewModelInstance(.viewModelDefault(from: .name("Mascot")))
            apply(dragon, to: instance)
            try await stateMachine.bindViewModelInstances(main: instance)
            let rive = try await Rive(file: file, artboard: artboard, stateMachine: stateMachine)
            self.instance = instance
            self.rive = rive
            didFail = false
        } catch {
            // Leaving the screen while he loads isn't a failure.
            guard !Task.isCancelled else { return }
            didFail = true
            Self.logger.error("Failed to load the dragon: \(error.localizedDescription)")
        }
    }

    /// Changes him where he stands: his flame, his clothes, or his stage, which plays the hatch or
    /// the evolve.
    func update(to dragon: Dragon) {
        guard let instance else { return }
        apply(dragon, to: instance)
    }

    func play(_ reaction: DragonReaction) {
        instance?.fire(trigger: TriggerProperty(path: reaction.move.rawValue))
    }

    /// Calls `action` each time a finger pokes him, until the calling task is cancelled.
    func onPoke(_ action: () -> Void) async {
        guard let instance else { return }
        do {
            for try await _ in instance.stream(of: TriggerProperty(path: "tapped")) {
                action()
            }
        } catch {
            guard !Task.isCancelled else { return }
            Self.logger.error("Failed to listen for pokes: \(error.localizedDescription)")
        }
    }

    // MARK: - Private Methods
    private func apply(_ dragon: Dragon, to instance: ViewModelInstance) {
        instance.setValue(of: EnumProperty(path: "stage"), to: dragon.stage.rawValue)
        instance.setValue(of: NumberProperty(path: "heat"), to: Float(dragon.heat.value))
        instance.setValue(of: EnumProperty(path: "headwear"), to: dragon.outfit.headwear.rawValue)
        instance.setValue(of: EnumProperty(path: "neckwear"), to: dragon.outfit.neckwear.rawValue)
    }
}
