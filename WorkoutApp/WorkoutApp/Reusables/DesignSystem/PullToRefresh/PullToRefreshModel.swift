//
//  PullToRefreshModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 25.12.2026.
//

import SwiftUI

// MARK: - PullToRefreshModel
/// Where a pull to refresh is: how far it's pulled, whether letting go refreshes, and how much of
/// the gap for the indicator is held open.
@MainActor
@Observable
final class PullToRefreshModel {

    // MARK: - Phase
    enum Phase {
        case idle
        case refreshing
        /// The refresh is over and the gap is closing.
        case finishing
    }

    // MARK: - Constants
    /// How far to pull, in points of content movement, before letting go refreshes.
    static let threshold: CGFloat = 76
    /// The local reads take milliseconds; this is long enough to see that something happened.
    static let minimumDuration: Duration = .milliseconds(800)

    // MARK: - Properties
    private(set) var phase: Phase = .idle
    /// How much of the gap for the indicator is held open, 0–1.
    private(set) var hold: CGFloat = 0
    /// The pull when the finger let go, where the held gap takes over from the pull.
    private(set) var releasePull = PullToRefreshModel.threshold
    /// How much of the threshold is pulled, 0–1.
    private(set) var progress: CGFloat = 0
    /// Letting go now would refresh.
    private(set) var isArmed = false
    /// A finger opened the current gap. The scroll view can open one by itself: on a screen that
    /// hides the navigation bar, after coming back from one that shows it, letting go of a push up
    /// springs the content about 50 points too far down (an iOS bug, seen on 27.0).
    private(set) var isPulledByHand = false
    /// When the current refresh began, so the indicator turns from its starting position.
    private(set) var refreshStart: Date = .now

    @ObservationIgnored var isDragging = false

    // MARK: - Computed Properties
    /// Refreshing, or closing the gap afterwards.
    var isActive: Bool {
        phase != .idle
    }

    var showsIndicator: Bool {
        isPulledByHand || isActive
    }

    // MARK: - Public Methods
    func updatePull(_ pull: CGFloat) {
        let progress = min(1, pull / Self.threshold)
        if progress != self.progress {
            self.progress = progress
        }
        // Stays on after letting go, until the content is back, so a short pull's ring fades out.
        let isPulledByHand = pull > 0 && (isDragging || self.isPulledByHand)
        if isPulledByHand != self.isPulledByHand {
            self.isPulledByHand = isPulledByHand
        }
        let isArmed = phase == .idle && isDragging && pull >= Self.threshold
        if isArmed != self.isArmed {
            self.isArmed = isArmed
        }
    }

    /// The finger let go: that refreshes if the pull was armed. A pull held still from one refresh
    /// past its end isn't, so it doesn't refresh again.
    func release(at pull: CGFloat, action: @escaping () async -> Void) {
        let wasArmed = isArmed
        isArmed = false
        guard wasArmed, phase == .idle, pull > 0 else { return }
        releasePull = pull
        // Not animated: at this pull the held gap adds nothing yet, and it grows as the scroll
        // view bounces back.
        hold = 1
        run(action)
    }

    /// Refreshes without a pull, opening the gap with an animation.
    func refresh(action: @escaping () async -> Void) {
        guard phase == .idle else { return }
        releasePull = Self.threshold
        withAnimation(.smooth(duration: 0.35)) {
            hold = 1
        }
        run(action)
    }

    // MARK: - Private Methods
    private func run(_ action: @escaping () async -> Void) {
        phase = .refreshing
        refreshStart = .now
        AccessibilityNotification.Announcement("Refreshing").post()

        Task {
            let earliestFinish = ContinuousClock.now + Self.minimumDuration
            await action()
            try? await Task.sleep(until: earliestFinish)
            finish()
        }
    }

    private func finish() {
        phase = .finishing
        withAnimation(.smooth(duration: 0.35)) {
            hold = 0
        } completion: {
            self.phase = .idle
        }
    }
}
