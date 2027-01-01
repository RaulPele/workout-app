//
//  LiveWorkoutRequestLog.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation

// MARK: - LiveWorkoutRequestLog
/// The last requests from the iPhone, so one that arrives twice is only dealt with once.
struct LiveWorkoutRequestLog {

    // MARK: - Properties
    /// The ones that couldn't be done. The iPhone is told, or it would wait for them.
    private(set) var declinedIDs: [UUID] = []
    private var handledIDs: [UUID] = []

    /// More than can arrive before they expire.
    private static let capacity = 20

    // MARK: - Public Methods
    func contains(_ request: LiveWorkoutRequest) -> Bool {
        handledIDs.contains(request.id)
    }

    mutating func add(_ request: LiveWorkoutRequest, isDone: Bool) {
        handledIDs = (handledIDs + [request.id]).suffix(Self.capacity)
        if !isDone {
            declinedIDs = (declinedIDs + [request.id]).suffix(Self.capacity)
        }
    }
}
