//
//  SampleDataRecord.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Foundation

// MARK: - SampleDataRecord
/// The IDs of everything the developer screen created. Only these are ever deleted.
struct SampleDataRecord: Codable, Equatable, Sendable {

    // MARK: - Properties
    var sessionIDs: Set<UUID> = []
    var templateIDs: Set<UUID> = []
    /// Exercises the tool added to the Exercises library (catalog ids such as "Barbell_Squat").
    var exerciseDefinitionIDs: Set<String> = []

    var isEmpty: Bool {
        sessionIDs.isEmpty && templateIDs.isEmpty && exerciseDefinitionIDs.isEmpty
    }
}
#endif
