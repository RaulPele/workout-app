//
//  SeededRandomNumberGenerator.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - SeededRandomNumberGenerator
/// SplitMix64: a small, fast generator that gives the same numbers for the same seed, so sample
/// data comes out the same every time.
struct SeededRandomNumberGenerator: RandomNumberGenerator {

    // MARK: - Properties
    private var state: UInt64

    // MARK: - Initializers
    init(seed: UInt64) {
        state = seed
    }

    // MARK: - RandomNumberGenerator
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }

    // MARK: - Helpers
    /// A random (version 4) UUID drawn from this generator, so IDs repeat with the seed too.
    mutating func nextUUID() -> UUID {
        let high = next()
        let low = next()
        var bytes = [UInt8](repeating: 0, count: 16)
        for index in 0..<8 {
            bytes[index] = UInt8(truncatingIfNeeded: high >> (8 * index))
            bytes[index + 8] = UInt8(truncatingIfNeeded: low >> (8 * index))
        }
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }

    /// `true` with the given probability (0–1).
    mutating func chance(_ probability: Double) -> Bool {
        Double.random(in: 0..<1, using: &self) < probability
    }
}

// MARK: - UUID
extension UUID {

    /// A seed made from the UUID's bytes, stable across launches (unlike `hashValue`).
    var seed: UInt64 {
        withUnsafeBytes(of: uuid) { buffer in
            buffer.enumerated().reduce(UInt64(0xCBF2_9CE4_8422_2325)) { hash, element in
                (hash ^ UInt64(element.element)) &* 0x0000_0100_0000_01B3
            }
        }
    }
}
