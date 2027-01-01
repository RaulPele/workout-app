//
//  ProfileHeader.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import Foundation

// MARK: - ProfileHeader
/// What Profile's header shows: the signed-in user's name, or their email when Apple didn't share a name,
/// and up to two initials for the avatar. Without an account it says that none is needed.
struct ProfileHeader: Equatable {

    // MARK: - Properties
    /// The display name, else the email, else "Your account"; "Not signed in" without an account.
    let title: String
    let subtitle: String
    /// `true` when the title is an email, which is shown smaller and on one line.
    let isTitleEmail: Bool
    /// Up to two letters for the avatar, e.g. "RP"; `nil` shows a person symbol.
    let initials: String?

    // MARK: - Initializers
    init(user: AuthUser?) {
        subtitle = user == nil ? "You don't need an account to train." : "Signed in with Apple"
        if let name = user?.displayName?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty {
            title = name
            isTitleEmail = false
            initials = Self.initials(from: name.split { $0.isWhitespace })
        } else if let email = user?.email?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty {
            title = email
            isTitleEmail = true
            // "raul.pele@…" → "RP": the words of the part before the @.
            let localPart = email.split(separator: "@").first ?? ""
            initials = Self.initials(from: localPart.split { ".-_+".contains($0) })
        } else {
            title = user == nil ? "Not signed in" : "Your account"
            isTitleEmail = false
            initials = nil
        }
    }

    // MARK: - Private Methods
    /// The first letters of the first and last words, e.g. "RP" for "Raul Pele".
    private static func initials(from words: [Substring]) -> String? {
        let firstWord = words.first
        let lastWord = words.count > 1 ? words.last : nil
        let letters = [firstWord, lastWord].compactMap { $0?.first(where: \.isLetter) }
        guard !letters.isEmpty else { return nil }
        return String(letters).uppercased()
    }
}
