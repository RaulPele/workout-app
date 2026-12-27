//
//  DragonSnapshot.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import CoreGraphics
import Foundation
import Metal
import RiveRuntime

// MARK: - DragonSnapshot
/// Takes a picture of the dragon in one pose, for images that get shared: `ImageRenderer` can't
/// capture the live `DragonView`. He's drawn off screen by his own Rive file, so he has on
/// whatever he's wearing and burns as hot as he does right now.
@MainActor
enum DragonSnapshot {

    // MARK: - SnapshotError
    enum SnapshotError: Error {
        case noTexture
        case notDrawn
    }

    // MARK: - Properties
    /// The pictures' pixels per artboard point.
    static let scale: CGFloat = 2

    // MARK: - Public Methods
    /// The dragon on a transparent background, cropped to the pose. Every outfit gets the same
    /// crop, so changing clothes doesn't move him.
    static func picture(of dragon: Dragon, pose: DragonPose) async throws -> CGImage {
        let stage = dragon.stage.posed
        let file = try await DragonFile.sharing.load()
        let artboard = try await file.createArtboard("Dragon")
        let stateMachine = try await artboard.createStateMachine("Main")
        let instance = try await file.createViewModelInstance(.viewModelDefault(from: .name("Mascot")))
        instance.setValue(of: EnumProperty(path: "stage"), to: (pose == .grown ? stage.previous : stage).rawValue)
        instance.setValue(of: NumberProperty(path: "heat"), to: Float(dragon.heat.value))
        instance.setValue(of: EnumProperty(path: "headwear"), to: dragon.outfit.headwear.rawValue)
        instance.setValue(of: EnumProperty(path: "neckwear"), to: dragon.outfit.neckwear.rawValue)
        try await stateMachine.bindViewModelInstances(main: instance)
        let rive = try await Rive(file: file, artboard: artboard, stateMachine: stateMachine)

        // He settles first, as he does on screen.
        stateMachine.advance(by: 0)
        play(0.6, on: stateMachine)
        if let move = pose.move {
            instance.fire(trigger: TriggerProperty(path: move.rawValue))
        } else {
            instance.setValue(of: EnumProperty(path: "stage"), to: stage.rawValue)
        }
        play(pose.moment(at: stage), on: stateMachine)

        let texture = try await draw(rive)
        return try image(from: texture, croppedTo: pose.crop(at: stage))
    }

    // MARK: - Private Methods
    /// Moves the animation on frame by frame. In one leap it would skip the steps in between.
    private static func play(_ duration: TimeInterval, on stateMachine: StateMachine) {
        let framesPerSecond = 60.0
        for _ in 0..<Int((duration * framesPerSecond).rounded()) {
            stateMachine.advance(by: 1 / framesPerSecond)
        }
    }

    private static func draw(_ rive: Rive) async throws -> any MTLTexture {
        let side = Int(640 * scale)
        let configuration = RiveUIRendererConfiguration(rive: rive, drawableSize: CGSize(width: side, height: side))
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: configuration.pixelFormat,
            width: side,
            height: side,
            mipmapped: false
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .shared
        guard let device = MTLCreateSystemDefaultDevice(), let texture = device.makeTexture(descriptor: descriptor) else {
            throw SnapshotError.noTexture
        }

        // Rive calls back on its own thread, so these can't belong to the main actor.
        let renderer = rive.makeRenderer()
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            renderer.draw(
                configuration,
                to: texture,
                from: device,
                onDraw: { @Sendable buffer in
                    buffer.addCompletedHandler { @Sendable buffer in
                        // The GPU turns the work down while the app is in the background.
                        if buffer.status == .completed {
                            continuation.resume()
                        } else {
                            continuation.resume(throwing: buffer.error ?? SnapshotError.notDrawn)
                        }
                    }
                },
                onSkipped: { @Sendable in continuation.resume(throwing: SnapshotError.notDrawn) },
                onError: { @Sendable error in continuation.resume(throwing: error) }
            )
        }
        // Nothing else holds on to the renderer while it draws.
        withExtendedLifetime(renderer) {}
        return texture
    }

    private static func image(from texture: any MTLTexture, croppedTo crop: CGRect) throws -> CGImage {
        let region = MTLRegionMake2D(
            Int(crop.minX * scale),
            Int(crop.minY * scale),
            Int(crop.width * scale),
            Int(crop.height * scale)
        )
        let bytesPerRow = region.size.width * 4
        var pixels = Data(count: bytesPerRow * region.size.height)
        pixels.withUnsafeMutableBytes { buffer in
            guard let address = buffer.baseAddress else { return }
            texture.getBytes(address, bytesPerRow: bytesPerRow, from: region, mipmapLevel: 0)
        }
        let bitmapInfo = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        guard let provider = CGDataProvider(data: pixels as CFData),
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let image = CGImage(
                width: region.size.width,
                height: region.size.height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: bytesPerRow,
                space: space,
                bitmapInfo: CGBitmapInfo(rawValue: bitmapInfo),
                provider: provider,
                decode: nil,
                shouldInterpolate: true,
                intent: .defaultIntent
              )
        else {
            throw SnapshotError.notDrawn
        }
        return image
    }
}

// MARK: - DragonStage
private extension DragonStage {
    /// The stage that poses for this one. A finished workout hatches the egg, so the egg has no
    /// poses of its own.
    var posed: DragonStage {
        self == .egg ? .hatchling : drawn
    }

    /// The stage he grew out of.
    var previous: DragonStage {
        self == .hatchling ? .egg : .hatchling
    }
}

// MARK: - DragonPose
private extension DragonPose {
    /// What sets the pose off. `nil` when growing does.
    var move: DragonReaction.Move? {
        switch self {
        case .flex, .flexWithFire: .flex
        case .flightWithFire: .flight
        case .fireball: .fireball
        case .grown: nil
        }
    }

    /// The seconds into the move when he looks his best.
    func moment(at stage: DragonStage) -> TimeInterval {
        switch self {
        case .flex: 1.2
        case .flexWithFire: 0.8
        case .flightWithFire: 1.1
        case .fireball: 1
        case .grown: stage == .hatchling ? 2.15 : 1.8
        }
    }

    /// The part of the artboard he takes up, fire and sparks included, in artboard points and with
    /// a little room around him. The flight leaves out his shadow, far below him.
    func crop(at stage: DragonStage) -> CGRect {
        switch (self, stage) {
        case (.flex, .hatchling): CGRect(x: 131, y: 208, width: 411, height: 432)
        case (.flex, _): CGRect(x: 108, y: 164, width: 451, height: 476)
        case (.flexWithFire, .hatchling): CGRect(x: 25, y: 202, width: 513, height: 438)
        case (.flexWithFire, _): CGRect(x: 58, y: 159, width: 497, height: 481)
        case (.flightWithFire, .hatchling): CGRect(x: 66, y: 125, width: 550, height: 435)
        case (.flightWithFire, _): CGRect(x: 77, y: 32, width: 521, height: 462)
        case (.fireball, .hatchling): CGRect(x: 138, y: 193, width: 471, height: 447)
        case (.fireball, _): CGRect(x: 109, y: 149, width: 478, height: 491)
        case (.grown, .hatchling): CGRect(x: 56, y: 191, width: 549, height: 449)
        case (.grown, _): CGRect(x: 98, y: 149, width: 462, height: 491)
        }
    }
}
