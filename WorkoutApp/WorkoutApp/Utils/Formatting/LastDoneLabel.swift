//
//  LastDoneLabel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import Foundation

// MARK: - LastDoneLabel
/// When something was last done, short enough for the corner of a card: "Today", "Yesterday",
/// "Fri 4 Dec" this year, "4 Dec 2025" in an earlier one, or "Not done yet". Dates follow the
/// user's own date format.
struct LastDoneLabel: Equatable, Sendable {

    // MARK: - Properties
    /// "Today", "Fri 4 Dec", "Not done yet".
    let text: String
    /// The day as VoiceOver should say it: "today", "Friday 4 December", "4 December 2025".
    /// `nil` when it was never done.
    let spokenDay: String?

    /// "Last done today", "Not done yet".
    var accessibilityLabel: String {
        spokenDay.map { "Last done \($0)" } ?? text
    }

    static let notDoneYet = LastDoneLabel(text: "Not done yet", spokenDay: nil)

    // MARK: - Initializers
    init(text: String, spokenDay: String?) {
        self.text = text
        self.spokenDay = spokenDay
    }

    /// "Not done yet" when `date` is `nil`.
    init(date: Date?, now: Date, calendar: Calendar) {
        guard let date else {
            self = .notDoneYet
            return
        }

        let format = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now)

        if calendar.isDate(date, inSameDayAs: now) {
            self.init(text: "Today", spokenDay: "today")
        } else if let yesterday, calendar.isDate(date, inSameDayAs: yesterday) {
            self.init(text: "Yesterday", spokenDay: "yesterday")
        } else if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            self.init(
                text: date.formatted(format.weekday(.abbreviated).day().month(.abbreviated)),
                spokenDay: date.formatted(format.weekday(.wide).day().month(.wide))
            )
        } else {
            self.init(
                text: date.formatted(format.day().month(.abbreviated).year()),
                spokenDay: date.formatted(format.day().month(.wide).year())
            )
        }
    }
}
