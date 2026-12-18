//
//  TemplateVolumeTrendView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 18.12.2026.
//

import SwiftUI

// MARK: - TemplateVolumeTrendView
/// The line in "Volume per session": a point per session, equally spaced, with the first and
/// latest sessions' days under its ends. VoiceOver reads it as one summary.
struct TemplateVolumeTrendView: View {

    // MARK: - Properties
    let summary: TemplateVolumeSummary

    @ScaledMetric(relativeTo: .caption) private var lineHeight: CGFloat = 44

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SparklineView(values: summary.volumes)
                .frame(height: min(lineHeight, 88))

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(summary.firstDayText ?? "")
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(summary.latestDayText ?? "")
            }
            .appFont(.caption)
            .foregroundStyle(.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary.trendAccessibilityLabel ?? "")
        .accessibilityValue(summary.trendAccessibilityValue ?? "")
    }
}

// MARK: - Previews
#Preview {
    let pushDay = SampleHistory.preview.templates[0]
    let sessions = SampleHistory.preview.sessions.filter { $0.workoutTemplate.id == pushDay.id }

    TemplateVolumeTrendView(summary: TemplateVolumeSummary(sessions: sessions, now: .now, calendar: .current))
        .cardStyle()
        .padding(20)
        .frame(maxHeight: .infinity)
        .background(Color.appBackground)
}
