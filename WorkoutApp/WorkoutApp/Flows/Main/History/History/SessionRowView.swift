//
//  SessionRowView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

import SwiftUI

// MARK: - SessionRowView
/// A logged session as a row in a `RowsCardView`: the day, the workout's name, its start time,
/// length and sets, and the volume lifted.
struct SessionRowView: View {

    // MARK: - Properties
    let session: WorkoutSession

    /// The day the session is listed under; matches how sessions are grouped into weeks.
    private var date: Date? {
        session.endDate ?? session.startDate
    }

    /// "18:02 · 54 min · 18 sets"
    private var detailText: String {
        var parts: [String] = []
        if let startDate = session.startDate {
            parts.append(startDate.formatted(date: .omitted, time: .shortened))
        }
        if let duration = session.resolvedDuration {
            parts.append(duration.minutesFormatted)
        }
        let sets = session.completedSetCount
        parts.append("\(sets) \(sets == 1 ? "set" : "sets")")
        return parts.joined(separator: " · ")
    }

    // MARK: - Body
    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                if let date {
                    Text(date, format: .dateTime.day())
                        .appFont(.stat)
                        .foregroundStyle(.textPrimary)
                    Text(date, format: .dateTime.weekday(.abbreviated))
                        .appFont(.caption)
                        .foregroundStyle(.textSecondary)
                } else {
                    Text("–")
                        .appFont(.stat)
                        .foregroundStyle(.textSecondary)
                }
            }
            .frame(minWidth: 34)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(date?.formatted(.dateTime.weekday(.wide).day().month(.wide)) ?? "No date")

            VStack(alignment: .leading, spacing: 2) {
                Text(session.workoutTemplate.name)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)
                    .lineLimit(2)

                Text(detailText)
                    .appFont(.caption)
                    .foregroundStyle(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if session.volume > 0 {
                Text(session.volume.volumeCompactFormatted)
                    .appFont(.body)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundStyle(.textPrimary)
                    .accessibilityLabel("\(session.volume.volumeFormatted) lifted")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(minHeight: 68)
        // A fill of its own so the row lifts cleanly into the zoom transition.
        .background(Color.surface)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews
#Preview {
    RowsCardView(items: Array(WorkoutSession.mockedHistory.prefix(4))) { session in
        SessionRowView(session: session)
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
