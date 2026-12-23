import XCTest

/// Watch-side steps of the `sync-reliability` and `sessions-without-healthkit` suites. The checks that
/// matter for those happen on the iPhone or in what the watch receives from it.
final class WatchSyncTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// The watch's template list must never go blank because the iPhone app started and pushed its empty,
    /// not-yet-loaded list. The run script starts or kills the iPhone app around this test; the test opens
    /// the list and watches it for `OBSERVE_SECONDS` (default 30).
    ///
    /// `RELAUNCH=0` keeps the watch app's current instance instead of starting it fresh.
    @MainActor
    func testTemplateListStaysFilled() throws {
        let watch = RedesignedWatchApp(test: self)
        let observeFor = TimeInterval(RunParameter.int("OBSERVE_SECONDS") ?? 30)

        try watch.launchToTemplateList(relaunch: RunParameter.value("RELAUNCH") != "0")
        let initialRows = watch.templateRowCount(watch.app.screen(onScreenOnly: false))
        attachScreenshot("Template list at the start")

        var fewest = initialRows
        var emptyAt: TimeInterval?
        var unreadable = 0
        let started = Date()
        while Date().timeIntervalSince(started) < observeFor {
            // A snapshot taken while the screen is asleep has no elements either, so only count readings
            // taken while the app is frontmost.
            guard watch.app.state == .runningForeground, let screen = watch.app.screenIfReadable(onScreenOnly: false) else {
                unreadable += 1
                idle(1)
                continue
            }
            let rows = watch.templateRowCount(screen)
            fewest = min(fewest, rows)
            if rows == 0, emptyAt == nil {
                emptyAt = Date().timeIntervalSince(started)
                attachScreenshot("Template list went empty")
            }
            idle(1)
        }
        RunReport.note("watch_template_rows", "\(initialRows) at start, fewest \(fewest) over \(Int(observeFor)) s (\(unreadable) unreadable readings)")
        if let emptyAt {
            XCTFail("The watch's template list went empty \(Int(emptyAt)) s into watching")
        }
    }

    /// Runs a short workout without logging a set and ends it from Controls, so the watch sends the
    /// session to the iPhone. `DURATION` sets how long it runs in seconds (default 20).
    @MainActor
    func testShortWorkoutEndedFromControls() throws {
        let watch = RedesignedWatchApp(test: self)
        try watch.launchToTemplateList()
        let workout = try watch.startWorkout()
        try watch.controls.waitUntilRunning()
        idle(TimeInterval(RunParameter.int("DURATION") ?? 20))
        attachScreenshot("Workout before ending")

        let tapped = try watch.controls.endWorkout()
        _ = try watch.waitForSummary(after: tapped)
        let result = try watch.finishSummary()
        RunReport.savedWorkout(template: workout.template, start: workout.start, outcome: result.saved ? "saved" : "Not Saved")
        XCTAssertTrue(result.saved, "The workout wasn't saved to Apple Health (the summary showed Not Saved)")
        RunReport.note("expected_sets", "0")
    }

    /// The iPhone sends back what was logged once it has a finished workout, so the next one shows it as
    /// "Last time" and starts logging at that weight. Saves one workout and discards a second one.
    ///
    /// `SYNC_TIMEOUT` is how long the round trip may take in seconds (default 120).
    @MainActor
    func testLastTimeFollowsTheLatestWorkout() throws {
        let watch = RedesignedWatchApp(test: self)
        try watch.launchToTemplateList()
        let workout = try watch.startWorkout()
        try watch.controls.waitUntilRunning()
        let before = watch.lastTime()

        // One rep more than the target, or two when that's what last time says already.
        var extraReps = 1
        let target = try watch.loggingDefaults()
        if let reps = target.reps.split(separator: " ").first.flatMap({ Int($0) }), before?.hasSuffix(" \(reps + 1) reps") == true {
            extraReps = 2
        }
        let logged = try watch.logSet(extraReps: extraReps)
        let tapped = try watch.controls.endWorkout()
        _ = try watch.waitForSummary(after: tapped)
        let result = try watch.finishSummary()
        RunReport.savedWorkout(template: workout.template, start: workout.start, outcome: result.saved ? "saved" : "Not Saved")

        let expected = ["Last time", logged.weight == "0 kg" ? nil : logged.weight, logged.reps].compactMap(\.self).joined(separator: ", ")
        RunReport.note("last_time", "\(before ?? "none") before, expecting \(expected)")
        XCTAssertNotEqual(before, expected, "The test has to log something other than last time")

        // Counted on the watch itself, so it's there before the iPhone answers.
        let listStreak = watch.listStreak()
        RunReport.note("streak", "day \(result.streakDay.map(String.init) ?? "?") on the summary, \(listStreak.map(String.init) ?? "none") on the list")

        let next = try watch.startWorkout(named: workout.template)
        try watch.controls.waitUntilRunning()
        let started = Date()
        let updated = waitUntil(timeout: TimeInterval(RunParameter.int("SYNC_TIMEOUT") ?? 120), pollEvery: 2) {
            watch.lastTime() == expected
        }
        RunReport.note("last_time_updated", updated ? String(format: "%.0f s into the next workout", Date().timeIntervalSince(started)) : "no")
        attachScreenshot("Last time in the next workout")
        let shown = watch.lastTime()
        let defaults = try watch.loggingDefaults()

        try watch.controls.discardWorkout()
        RunReport.savedWorkout(template: next.template, start: next.start, outcome: "discarded, so it shouldn't be in Apple Health")
        XCTAssertEqual(shown, expected, "The set page should show what was just logged")
        if result.saved {
            XCTAssertNotNil(result.streakDay, "The summary should say which day of the streak it is")
            if watch.app.screenFrame.height > 205 { XCTAssertEqual(listStreak, result.streakDay, "The list should show the summary's streak") }
        }
        XCTAssertEqual(defaults.weight, logged.weight, "Logging should start at last time's weight")
    }
}
