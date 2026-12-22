//
//  OpenPresentations.swift
//  WorkoutApp
//
//  Created by Raul Pele on 22.12.2026.
//

import Observation
import SwiftUI

// MARK: - OpenPresentations
/// Which sheets, covers and alerts are open over the tabs, so Workout complete can wait for them.
/// SwiftUI drops a cover that's presented while something else is, and an editor shouldn't be
/// interrupted anyway.
@MainActor
@Observable
final class OpenPresentations {

    // MARK: - Properties
    private var openIDs: Set<UUID> = []
    @ObservationIgnored private var closings: [UUID: Task<Void, Never>] = [:]

    /// Long enough for a sheet to slide away.
    private static let closingTime: Duration = .seconds(0.6)

    // MARK: - Computed Properties
    var isEmpty: Bool {
        openIDs.isEmpty
    }

    // MARK: - Public Methods
    /// One that closes still counts while it slides away.
    func setOpen(_ isOpen: Bool, for id: UUID) {
        closings.removeValue(forKey: id)?.cancel()
        if isOpen {
            openIDs.insert(id)
        } else if openIDs.contains(id) {
            closings[id] = Task {
                try? await Task.sleep(for: Self.closingTime)
                if !Task.isCancelled {
                    openIDs.remove(id)
                    closings[id] = nil
                }
            }
        }
    }
}

// MARK: - View Extension
extension View {
    /// Keeps Workout complete waiting while `isPresented`. For every sheet, cover, dialog or alert
    /// a tab's screens open; what those open themselves is covered by theirs.
    func holdsWorkoutComplete(while isPresented: Bool) -> some View {
        modifier(WorkoutCompleteHold(isPresented: isPresented))
    }
}

// MARK: - WorkoutCompleteHold
private struct WorkoutCompleteHold: ViewModifier {
    let isPresented: Bool

    @Environment(OpenPresentations.self) private var openPresentations: OpenPresentations?
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented) { _, isPresented in
                openPresentations?.setOpen(isPresented, for: id)
            }
    }
}
