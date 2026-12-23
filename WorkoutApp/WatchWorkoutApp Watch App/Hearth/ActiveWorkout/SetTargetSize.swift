//
//  SetTargetSize.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

// MARK: - SetTargetSize
/// How much room the current set's target takes, from the fullest to the tightest. The smaller ones are for
/// exercise names that need more lines than a small screen has.
enum SetTargetSize: CaseIterable {
    case regular
    /// The name and last time's set in smaller text.
    case smallText
    /// Also without the bar, which "Set 2 of 4" says too.
    case noBar
    /// Also with a smaller number.
    case smallNumber
    /// Also without last time's set.
    case essential

    // MARK: - Properties
    var nameStyle: AppTextStyle {
        self == .regular ? .headline : .caption
    }

    var repsStyle: AppTextStyle {
        self == .smallNumber || self == .essential ? .stat : .display
    }

    var lastTimeStyle: AppTextStyle {
        self == .regular ? .body : .caption
    }

    var showsBar: Bool {
        self == .regular || self == .smallText
    }

    var showsLastTime: Bool {
        self != .essential
    }
}
