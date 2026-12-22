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
}
