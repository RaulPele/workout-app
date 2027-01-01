//
//  WatchNoticeCardView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 01.01.2027.
//

import SwiftUI

// MARK: - WatchNoticeCardView
/// Says that the Watch didn't do what was asked from this iPhone, over the button that tries again.
struct WatchNoticeCardView: View {

    // MARK: - Properties
    let notice: WatchNotice

    // MARK: - Body
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .appFont(.headline)
                .foregroundStyle(.danger)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(notice.title)
                    .appFont(.headline)
                    .foregroundStyle(.textPrimary)

                Text(notice.message)
                    .appFont(.body)
                    .foregroundStyle(.textSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(
            cornerRadius: CardStyle.compactCornerRadius,
            padding: EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
        )
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(PhoneWorkoutAccessibilityID.watchNotice)
        .onChange(of: notice, initial: true) { _, notice in
            AccessibilityNotification.Announcement("\(notice.title). \(notice.message)").post()
        }
    }
}

// MARK: - Previews
#Preview {
    VStack(spacing: 24) {
        if let notice = WatchNotice(state: .noAnswer(.logSet(WorkoutSetID(exerciseID: UUID(), number: 2), reps: 6, weight: 80))) {
            WatchNoticeCardView(notice: notice)
        }
        if let notice = WatchNotice(state: .declined(.discard(loggedSetCount: 0))) {
            WatchNoticeCardView(notice: notice)
        }
    }
    .padding(20)
    .frame(maxHeight: .infinity)
    .background(Color.appBackground)
}
