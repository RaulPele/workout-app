//
//  TimeInterval+Formatting.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.11.2026.
//

import Foundation

extension TimeInterval {

    /// Minutes and seconds, e.g. "1:30". Used for rest times.
    var restFormatted: String {
        Duration.seconds(self).formatted(.time(pattern: .minuteSecond))
    }

    /// Short workout length, e.g. "52 min" or "1 hr, 5 min".
    var durationFormatted: String {
        let duration = Duration.seconds(self)
        if self < 60 {
            return duration.formatted(.units(allowed: [.seconds], width: .abbreviated))
        }
        return duration.formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    /// Workout length in whole minutes, for a line of facts, e.g. "54 min" or "61 min".
    var minutesFormatted: String {
        Duration.seconds(self).formatted(.units(allowed: [.minutes], width: .abbreviated))
    }

    /// The tightest workout length, for totals in a header, e.g. "4h 22m" or "45m".
    var durationCompactFormatted: String {
        Duration.seconds(self).formatted(.units(allowed: [.hours, .minutes], width: .narrow))
    }

    /// A stopwatch reading, e.g. "54:12" or "1:05:12".
    var clockFormatted: String {
        let duration = Duration.seconds(self)
        return self < 3600
            ? duration.formatted(.time(pattern: .minuteSecond))
            : duration.formatted(.time(pattern: .hourMinuteSecond))
    }
}

extension Double {

    /// A weight in kilograms, e.g. "62.5 kg" or "6,240 kg".
    var kilogramsFormatted: String {
        "\(formatted(.number.precision(.fractionLength(0...1)))) kg"
    }

    /// A total weight lifted in whole kilograms, e.g. "6,420 kg": half kilos are noise in a total.
    var volumeFormatted: String {
        "\(rounded().formatted(.number.precision(.fractionLength(0)))) kg"
    }

    /// A short volume for a row's trailing number: tonnes from 1,000 kg ("6.4 t"), kilograms below ("850 kg").
    var volumeCompactFormatted: String {
        guard self >= 1000 else { return volumeFormatted }
        return "\((self / 1000).formatted(.number.precision(.fractionLength(0...1)))) t"
    }

    /// A volume as VoiceOver should say it, matching `volumeCompactFormatted`: "29.3 tonnes",
    /// "850 kilograms", "Nothing lifted".
    var volumeSpokenFormatted: String {
        guard self > 0 else { return "Nothing lifted" }
        guard self >= 1000 else {
            return "\(rounded().formatted(.number.precision(.fractionLength(0)))) kilograms"
        }
        return "\((self / 1000).formatted(.number.precision(.fractionLength(0...1)))) tonnes"
    }
}
