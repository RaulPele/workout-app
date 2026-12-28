//
//  View+Feedback.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - Feedback
extension View {

    /// The error buzz whenever there's a new error message to show.
    func errorFeedback(for message: String?) -> some View {
        sensoryFeedback(.error, trigger: message) { _, message in
            message != nil
        }
    }

    /// A firm tap each time something was deleted. `count` goes up by one per deletion.
    func deletionFeedback(for count: Int) -> some View {
        sensoryFeedback(.impact(weight: .medium), trigger: count)
    }
}
