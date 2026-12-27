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
/// Makes the cards of one workout, one in each style: takes the dragon's picture, then draws the
/// card around it. The style shared last comes up first the next time.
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
    /// The card in the middle of the screen. The scroll view sets it to `nil` when there's none.
    var scrolledStyle: ShareCardStyle?
    private var cards: [ShareCardStyle: CardState] = [:]

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let onClose: () -> Void

    private static let lastStyleKey = "lastSharedCardStyle"
    private static let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? "WorkoutApp",
        category: "ShareWorkout"
    )

    // MARK: - Computed Properties
    var selectedStyle: ShareCardStyle {
        scrolledStyle ?? .poster
    }

    // MARK: - Initializers
    init(content: ShareCardContent, defaults: UserDefaults = .standard, onClose: @escaping () -> Void) {
        self.content = content
        self.defaults = defaults
        self.onClose = onClose
        scrolledStyle = defaults.string(forKey: Self.lastStyleKey).flatMap(ShareCardStyle.init) ?? .poster
    }

    // MARK: - Public Methods
    func card(in style: ShareCardStyle) -> CardState {
        cards[style] ?? .loading
    }

    /// Makes the cards, once. The one on screen comes first.
    func loadCards() async {
        var pictures: [DragonPose: CGImage] = [:]
        let first = selectedStyle
        for style in [first] + ShareCardStyle.allCases.filter({ $0 != first }) where cards[style] == nil {
            let pose = style.pose(for: content)
            if pictures[pose] == nil {
                pictures[pose] = await picture(in: pose)
            }
            guard !Task.isCancelled else { return }
            let image = ShareCardImage(style: style, content: content, picture: pictures[pose]) { [defaults] in
                defaults.set(style.rawValue, forKey: Self.lastStyleKey)
            }
            cards[style] = image.map { .ready($0) } ?? .failed
        }
    }

    /// Moves to the next card, or the one before it. It stops at the ends.
    func showCard(offsetBy offset: Int) {
        let styles = ShareCardStyle.allCases
        guard let index = styles.firstIndex(of: selectedStyle), styles.indices.contains(index + offset) else { return }
        scrolledStyle = styles[index + offset]
    }

    func handleCloseTapped() {
        onClose()
    }

    // MARK: - Private Methods
    /// `nil` when it can't be taken: the cards have a still picture for that.
    private func picture(in pose: DragonPose) async -> CGImage? {
        do {
            return try await DragonSnapshot.picture(of: content.dragon, pose: pose)
        } catch {
            Self.logger.error("Failed to take the dragon's picture: \(error.localizedDescription)")
            return nil
        }
    }
}
