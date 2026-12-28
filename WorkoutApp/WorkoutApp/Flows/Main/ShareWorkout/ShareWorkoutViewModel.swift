//
//  ShareWorkoutViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 27.12.2026.
//

import CoreGraphics
import Foundation
import Observation

// MARK: - ShareWorkoutViewModel
/// Makes the card of one workout: takes the dragon's picture, then draws the card around it.
@MainActor
@Observable
final class ShareWorkoutViewModel: Identifiable {

    // MARK: - CardState
    enum CardState {
        case loading
        case ready(ShareCardImage)
        case failed
    }

    // MARK: - Properties
    let content: ShareCardContent
    private(set) var card: CardState = .loading

    @ObservationIgnored private let onClose: () -> Void

    private static let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "ShareWorkout"
    )

    // MARK: - Initializers
    init(content: ShareCardContent, onClose: @escaping () -> Void) {
        self.content = content
        self.onClose = onClose
    }

    // MARK: - Public Methods
    /// Makes the card, once.
    func loadCard() async {
        guard case .loading = card else { return }
        var picture: CGImage?
        do {
            picture = try await DragonSnapshot.picture(of: content.dragon, pose: content.pose)
        } catch {
            // The card has a still picture for this.
            Self.logger.error("Failed to take the dragon's picture: \(error.localizedDescription)")
        }
        guard !Task.isCancelled else { return }
        card = ShareCardImage(content: content, picture: picture).map { .ready($0) } ?? .failed
    }

    func handleCloseTapped() {
        onClose()
    }
}
