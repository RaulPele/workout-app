import XCTest

/// Watch-side steps of the `live-link` suite. Most change the workout, leave it running, and note what the iPhone
/// should show, which `PhoneLiveLinkTests` checks in the step after. The others check what was done on the iPhone.
final class LiveLinkWatchTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Starts a workout and logs nothing.
    @MainActor
    func testStart() throws {
        let watch = RedesignedWatchApp(test: self)
        try watch.launchToTemplateList()
        _ = try watch.startWorkout()
        try watch.controls.waitUntilRunning()
        try noteSet(on: watch)
        RunReport.note("expected_sets", "0")
        attachScreenshot("Started")
    }

    /// Starts a workout, logs a set, and leaves it resting.
    @MainActor
    func testStartAndRest() throws {
        let watch = RedesignedWatchApp(test: self)
        try watch.launchToTemplateList()
        _ = try watch.startWorkout()
        try watch.controls.waitUntilRunning()
        try watch.logSet()
        guard let remaining = watch.restRemaining() else {
            throw failure("There was no rest after the set. Pick a template with 2+ sets in its first exercise with TEMPLATE=<name>.", app: watch.app)
        }
        RunReport.note("rest_end", "\(Int(Date().timeIntervalSince1970) + remaining)")
        RunReport.note("expected_sets", "1")
        attachScreenshot("Resting")
    }

    /// Ends the rest, if it isn't over, and pauses.
    @MainActor
    func testPause() throws {
        let watch = try returnToWorkout()
        try endRest(on: watch)
        try watch.controls.pause()
        attachScreenshot("Paused")
    }

    /// Resumes, logs another set, and skips the rest, so the iPhone has the next set to show.
    @MainActor
    func testResumeAndLogASet() throws {
        let watch = try returnToWorkout()
        try watch.controls.resume()
        try waitForSet(on: watch)
        try watch.logSet()
        try endRest(on: watch)
        try waitForSet(on: watch)
        try noteSet(on: watch)
        RunReport.note("expected_sets", "\((RunParameter.int("EXPECTED_SETS") ?? 1) + 1)")
        attachScreenshot("The next set")
    }

    /// Opens the log sheet and leaves it open, so the iPhone can log that same set.
    @MainActor
    func testOpenLogSheet() throws {
        let watch = try returnToWorkout()
        try endRest(on: watch)
        try waitForSet(on: watch)
        guard let log = watch.app.buttonOnScreen(id: WatchAccessibilityID.ActiveSet.log) else {
            throw failure("No button to log a set", app: watch.app)
        }
        log.tap()
        try require(watch.app.buttons[WatchAccessibilityID.LogSet.save], "the save button in the log sheet", in: watch.app)
        attachScreenshot("The log sheet is open")
    }

    /// The iPhone logged a set and skipped the rest, went to another exercise, or started the workout: the Watch is
    /// on the set it says, with no sheet left open for the one before.
    @MainActor
    func testFollowsTheIPhone() throws {
        let watch = try returnToWorkout()
        let expected = RunParameter.value("CURRENT_SET")?.split(separator: "/").compactMap { Int($0) } ?? []
        var current: [Int] = []
        let follows = waitUntil(timeout: Timeout.ui) {
            let screen = watch.app.screen()
            current = screen.first(id: WatchAccessibilityID.ActiveSet.setCaption)?.numbers ?? []
            return !screen.has(id: WatchAccessibilityID.LogSet.save) && !expected.isEmpty
                && Array(current.prefix(expected.count)) == expected
        }
        guard follows else {
            throw failure("The Watch shows set \(current), or a sheet over it, and the iPhone \(expected)", app: watch.app)
        }
        attachScreenshot("After the iPhone's change")
    }

    /// Logs a set of the freestyle workout that the iPhone started, and skips the rest.
    @MainActor
    func testLogAFreestyleSet() throws {
        let watch = try returnToWorkout()
        try waitForSet(on: watch)
        try watch.logSet()
        try endRest(on: watch)
        try waitForSet(on: watch)
        guard let set = watch.app.screen().first(id: WatchAccessibilityID.ActiveSet.setCaption)?.numbers.first else {
            throw failure("The Watch doesn't say which set it's on", app: watch.app)
        }
        RunReport.note("current_set", "\(set)")
        RunReport.note("expected_sets", "1")
        attachScreenshot("A freestyle set logged")
    }

    /// The iPhone ended the workout: the summary is up by itself, with the sets of both.
    @MainActor
    func testSummaryAfterEndOnIPhone() throws {
        let watch = RedesignedWatchApp(test: self)
        watch.app.activate()
        _ = try watch.waitForSummary(after: .now)
        try finish(watch)
    }

    /// The iPhone discarded the workout.
    @MainActor
    func testListAfterDiscardOnIPhone() throws {
        let watch = RedesignedWatchApp(test: self)
        watch.app.activate()
        guard waitUntil(timeout: Timeout.healthKit, { watch.isTemplateList(watch.app.screen()) }) else {
            throw failure("Discarding on the iPhone didn't return the Watch to the workout list", app: watch.app)
        }
        reportEnd("discarded on the iPhone, so it shouldn't be in Apple Health")
    }

    /// Ends the workout and saves it.
    @MainActor
    func testEndAndSave() throws {
        let watch = try returnToWorkout()
        let tapped = try watch.controls.endWorkout()
        _ = try watch.waitForSummary(after: tapped)
        try finish(watch)
    }

    @MainActor
    private func finish(_ watch: RedesignedWatchApp) throws {
        let result = try watch.finishSummary()
        reportEnd(result.saved ? "saved" : "Not Saved")
        XCTAssertTrue(result.saved, "The workout wasn't saved to Apple Health (the summary showed Not Saved)")
        if let expected = RunParameter.int("EXPECTED_SETS"), let logged = result.setsLogged {
            XCTAssertEqual(logged, expected, "The summary should count the logged sets")
        }
    }

    /// Ends the workout, which has to be a short or empty one, and discards it.
    @MainActor
    func testDiscard() throws {
        let watch = try returnToWorkout()
        try watch.controls.discardWorkout()
        reportEnd("discarded, so it shouldn't be in Apple Health")
        guard waitUntil(timeout: Timeout.healthKit, { watch.isTemplateList(watch.app.screen()) }) else {
            throw failure("Discard didn't return to the workout list", app: watch.app)
        }
    }

    // MARK: - Private
    /// Brings the app forward without restarting it, and expects the workout the last step left.
    @MainActor
    private func returnToWorkout() throws -> RedesignedWatchApp {
        let watch = RedesignedWatchApp(test: self)
        watch.app.activate()
        guard waitUntil(timeout: Timeout.ui, { watch.isActiveWorkout(watch.app.screen()) }) else {
            throw failure("The workout the last step left running isn't on screen", app: watch.app)
        }
        return watch
    }

    /// The rest can end by itself between seeing it and tapping Skip.
    @MainActor
    private func endRest(on watch: RedesignedWatchApp) throws {
        let ended = waitUntil(timeout: Timeout.ui) {
            guard watch.isResting else { return true }
            if let skip = watch.app.buttonOnScreen(id: WatchAccessibilityID.Rest.skip) { skip.tap() }
            return false
        }
        guard ended else { throw failure("Skip didn't end the rest", app: watch.app) }
    }

    @MainActor
    private func waitForSet(on watch: RedesignedWatchApp) throws {
        let isShowing = waitUntil(timeout: Timeout.ui) {
            watch.app.screen().has(id: WatchAccessibilityID.ActiveSet.setCaption)
        }
        guard isShowing else { throw failure("The Watch doesn't show a set to do", app: watch.app) }
    }

    /// "2/4" for "Set 2 of 4".
    @MainActor
    private func noteSet(on watch: RedesignedWatchApp) throws {
        let numbers = watch.app.screen().first(id: WatchAccessibilityID.ActiveSet.setCaption)?.numbers ?? []
        guard numbers.count >= 2 else { throw failure("The Watch doesn't say which set it's on", app: watch.app) }
        RunReport.note("current_set", "\(numbers[0])/\(numbers[1])")
    }

    @MainActor
    private func reportEnd(_ outcome: String) {
        RunReport.savedWorkout(
            template: RunParameter.value("TEMPLATE") ?? "unknown template",
            start: RunParameter.date("WORKOUT_START") ?? .now,
            outcome: outcome
        )
    }
}
