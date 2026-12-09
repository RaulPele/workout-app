//
//  TimeOfDay.swift
//  WorkoutApp
//
//  Created by Raul Pele on 10.12.2026.
//

import Foundation

// MARK: - TimeOfDay
/// Part of the day, for Home's greeting: morning from 5:00, afternoon from 12:00, evening from
/// 17:00 until 4:59 the next morning.
enum TimeOfDay: Equatable {
    case morning
    case afternoon
    case evening

    // MARK: - Boundaries
    /// The hours each part starts at, in order.
    private static let startHours: [(hour: Int, timeOfDay: TimeOfDay)] = [
        (5, .morning),
        (12, .afternoon),
        (17, .evening)
    ]

    // MARK: - Initializers
    init(date: Date, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        self = Self.startHours.last { $0.hour <= hour }?.timeOfDay ?? .evening
    }

    // MARK: - Properties
    /// "Good morning", "Good afternoon", "Good evening".
    var greeting: String {
        switch self {
        case .morning: "Good morning"
        case .afternoon: "Good afternoon"
        case .evening: "Good evening"
        }
    }

    // MARK: - Public Methods
    /// The next moment Home's header or week card can change: the next greeting boundary or
    /// midnight, whichever comes first.
    static func nextChange(after date: Date, calendar: Calendar = .current) -> Date {
        let startOfDay = calendar.startOfDay(for: date)
        // Clock hours rather than hours after midnight, so a daylight-saving day still switches
        // at 12:00.
        let candidates = startHours.map(\.hour).compactMap { hour in
            calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date)
        } + [calendar.date(byAdding: .day, value: 1, to: startOfDay)].compactMap { $0 }
        return candidates.filter { $0 > date }.min() ?? date.addingTimeInterval(3600)
    }
}
