//
//  SetTargetSize.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

// MARK: - SetTargetSize
/// How much room the current set's target takes. The smaller ones are for exercise names that need more
/// lines than a small screen has.
enum SetTargetSize: CaseIterable {
    case regular
    /// The name in smaller text.
    case smallName
    /// Also a smaller number, and no bar.
    case smallest
}
