//
//  ExerciseMarks.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import Foundation

// MARK: - ExerciseMarks
/// What suggesting an exercise takes and the list doesn't say, from `ExerciseMarks.json`. An exercise without
/// marks is never suggested.
struct ExerciseMarks: Decodable, Hashable {

    // MARK: - Properties
    /// All of these at once. Empty for body weight alone.
    let needs: Set<TrainingEquipment>
    /// Exercises with the same movement are near-duplicates.
    let movement: String
    /// The fewest and the most reps that make sense, or `nil` for an exercise that isn't counted in reps.
    let reps: ClosedRange<Int>?
    /// One arm or leg at a time, so a set takes twice as long.
    let eachSide: Bool
    /// The sore areas it loads and the kinds of exercise it is. When unsure, it's in here.
    let leaveOutFor: Set<WorkoutAvoidance>

    // MARK: - Decodable
    private enum CodingKeys: String, CodingKey {
        case needs, movement, reps, eachSide, leaveOutFor
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        needs = try container.decode(Set<TrainingEquipment>.self, forKey: .needs)
        movement = try container.decode(String.self, forKey: .movement)
        // Written as [8, 12].
        reps = try container.decodeIfPresent(ClosedRange<Int>.self, forKey: .reps)
        eachSide = try container.decodeIfPresent(Bool.self, forKey: .eachSide) ?? false
        leaveOutFor = try container.decode(Set<WorkoutAvoidance>.self, forKey: .leaveOutFor)
    }

    // MARK: - Initializers
    init(
        needs: Set<TrainingEquipment>,
        movement: String,
        reps: ClosedRange<Int>?,
        eachSide: Bool = false,
        leaveOutFor: Set<WorkoutAvoidance>
    ) {
        self.needs = needs
        self.movement = movement
        self.reps = reps
        self.eachSide = eachSide
        self.leaveOutFor = leaveOutFor
    }
}

// MARK: - Mocked Data
extension ExerciseMarks {
    static let mockedBBBenchPress = ExerciseMarks(
        needs: [.barbell, .bench, .rack],
        movement: "bench press",
        reps: 3...20,
        leaveOutFor: [.shoulders, .elbows, .wrists]
    )

    static let mockedBBSquats = ExerciseMarks(
        needs: [.barbell, .rack],
        movement: "squat",
        reps: 3...20,
        leaveOutFor: [.knees, .lowerBack, .shoulders, .wrists, .hips, .ankles, .neck]
    )
}
