//
//  ActivityRingsView.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 11.05.2023.
//

import HealthKit
import SwiftUI

/// Apple's Activity rings for one day, empty until `summary` is set. VoiceOver doesn't see this view, so
/// describe the rings next to it.
struct ActivityRingsView: WKInterfaceObjectRepresentable {

    let summary: HKActivitySummary?

    func makeWKInterfaceObject(context: Context) -> WKInterfaceActivityRing {
        WKInterfaceActivityRing()
    }

    func updateWKInterfaceObject(_ activityRing: WKInterfaceActivityRing, context: Context) {
        activityRing.setActivitySummary(summary, animated: true)
    }
}
