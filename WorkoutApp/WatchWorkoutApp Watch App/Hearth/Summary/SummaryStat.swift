//
//  SummaryStat.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 22.12.2026.
//

import Foundation

// MARK: - SummaryStat
/// One total on the Summary screen, e.g. "Volume · 6,420 kg".
struct SummaryStat: Identifiable, Equatable {
    let label: String
    /// `nil` when it wasn't recorded, e.g. no heart rate. The row shows "--".
    let value: String?
    /// What VoiceOver says instead of `value`, for one it would read badly, e.g. "54:12".
    var spokenValue: String?
    let accessibilityID: String

    var id: String { accessibilityID }
}
