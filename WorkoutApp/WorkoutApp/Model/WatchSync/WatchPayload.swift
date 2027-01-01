//
//  WatchPayload.swift
//  WorkoutApp
//
//  Created by Raul Pele on 28.12.2026.
//

import Foundation

// MARK: - WatchPayload
/// How values travel between the iPhone and the Watch: JSON, compressed. The exercises that come with the app
/// carry long instructions, so a list of workouts is about four times smaller this way. WatchConnectivity can
/// refuse what's too big (`WCError.payloadTooLarge`), and Apple doesn't say how big that is.
///
/// Plain JSON, from versions before this one, still reads: a session can wait in the system's queue across an
/// update. Those versions can't read what's compressed.
enum WatchPayload {

    // MARK: - Properties
    /// Comes before the compressed JSON. Plain JSON never starts with it.
    private static let compressedMarker: UInt8 = 1

    // MARK: - Public Methods
    static func encode(_ value: some Encodable) throws -> Data {
        let json = try JSONEncoder().encode(value)
        let compressed = try (json as NSData).compressed(using: .zlib)
        return Data([compressedMarker]) + (compressed as Data)
    }

    static func decode<Value: Decodable>(_ type: Value.Type, from data: Data) throws -> Value {
        guard data.first == compressedMarker else {
            return try JSONDecoder().decode(type, from: data)
        }
        let json = try (Data(data.dropFirst()) as NSData).decompressed(using: .zlib)
        return try JSONDecoder().decode(type, from: json as Data)
    }
}
