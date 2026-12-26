//
//  LogNumberFormat.swift
//  WorkoutApp
//
//  Created by Raul Pele on 26.12.2026.
//

import Foundation

// MARK: - LogNumberFormat
/// How a set's number is typed, stepped and shown.
struct LogNumberFormat: Equatable {

    // MARK: - Properties
    let range: ClosedRange<Double>
    let step: Double
    let allowsDecimal: Bool

    /// Kilograms, with one decimal: that's what the whole app shows.
    static let weight = LogNumberFormat(range: 0...999, step: 2.5, allowsDecimal: true)
    static let reps = LogNumberFormat(range: 1...999, step: 1, allowsDecimal: false)

    private static let maximumWholeDigits = 3

    // MARK: - Public Methods
    /// "82.5", with the user's own decimal separator.
    func text(for value: Double) -> String {
        value.formatted(.number.grouping(.never).precision(.fractionLength(0...(allowsDecimal ? 1 : 0))))
    }

    /// Inside the range and rounded to what can be typed. The result is the closest `Double` to that decimal, so
    /// the same weight is always equal to itself: 30, never 30.000000000000004.
    func normalized(_ value: Double) -> Double {
        let scale: Double = allowsDecimal ? 10 : 1
        return (min(max(value, range.lowerBound), range.upperBound) * scale).rounded() / scale
    }

    func increased(_ value: Double) -> Double {
        normalized(value + step)
    }

    func decreased(_ value: Double) -> Double {
        normalized(value - step)
    }

    /// `nil` for text without a number. Takes a point or a comma, whatever the keyboard has.
    func value(from text: String) -> Double? {
        Double(text.replacing(",", with: ".")).map(normalized)
    }

    /// What's left of `text` without the characters that can't be in this number: letters, a second separator,
    /// a fourth digit.
    func filtered(_ text: String) -> String {
        var result = ""
        var wholeDigits = 0
        var hasSeparator = false
        var hasDecimal = false

        for character in text {
            if character.isWholeNumber {
                if hasSeparator, !hasDecimal {
                    hasDecimal = true
                    result.append(character)
                } else if !hasSeparator, wholeDigits < Self.maximumWholeDigits {
                    wholeDigits += 1
                    result.append(character)
                }
            } else if allowsDecimal, !hasSeparator, character == "." || character == "," {
                hasSeparator = true
                result.append(character)
            }
        }
        return result
    }
}
