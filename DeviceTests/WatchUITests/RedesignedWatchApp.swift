import XCTest

// MARK: - Redesigned watch app
/// Drives the watch app: the workouts list, the set page, the sheet that logs a set, the rest countdown,
/// the Controls page and the summary.
///
/// Finds everything by the identifiers in `WatchAccessibilityID`, which this target compiles from the
/// app's source, so a change of wording in the app doesn't break the tests.
@MainActor
struct RedesignedWatchApp {
    let app = XCUIApplication(bundleIdentifier: AppUnderTest.watchBundleID)
    let test: XCTestCase
    var controls: WatchControls { WatchControls(app: app, test: test) }

    private typealias ID = WatchAccessibilityID

    // MARK: - Launch
    /// Starts the app fresh (or brings it forward with `relaunch: false`) and waits for the template list
    /// to have rows. Throws, without touching anything, if a workout from an earlier run is still active
    /// or waiting to be resumed.
    func launchToTemplateList(relaunch: Bool = true) throws {
        if relaunch { app.launch() } else { app.activate() }
        var screen: [ScreenElement] = []
        // An empty or failed list can still fill in when the iPhone answers, so give it the full time.
        let settled = test.waitUntil(timeout: 30) {
            screen = app.screen()
            return isTemplateList(screen) || isBlocking(screen)
        }
        if screen.has(id: ID.HealthAccess.message) {
            throw test.failure("The watch app has no Health access. Allow it once on the watch, then rerun.", app: app)
        }
        if isBlocking(screen) {
            throw test.failure("A workout from an earlier run is still open on the watch. Finish it on the watch, then rerun.", app: app)
        }
        if screen.hasAny(ids: [ID.Workouts.empty, ID.Workouts.loadError]) {
            throw test.failure("The watch has no workout templates. Open the iPhone app once so it sends them.", app: app)
        }
        guard settled else { throw test.failure("The watch app didn't show its workout list", app: app) }
    }

    /// How many templates the list has, including the ones that need scrolling to.
    func templateRowCount(_ screen: [ScreenElement]) -> Int {
        screen.filter { $0.identifier.hasPrefix(ID.Workouts.rowPrefix) }.count
    }

    // MARK: - Starting
    /// Taps a template (the requested one, or the first) and waits for its first set. Returns the
    /// template's name and when it was tapped.
    func startWorkout(named requested: String? = RunParameter.value("TEMPLATE")) throws -> (template: String, start: Date) {
        let row = try templateRow(named: requested)
        let name = String(row.identifier.dropFirst(ID.Workouts.rowPrefix.count))
        let start = Date()
        row.tap()
        var screen: [ScreenElement] = []
        let started = test.waitUntil(timeout: Timeout.healthKit) {
            screen = app.screen()
            return screen.hasAny(ids: [ID.ActiveSet.setCaption, ID.StartError.message, ID.ActiveSet.noExercises])
        }
        if screen.has(id: ID.StartError.message) {
            throw test.failure("The watch couldn't start \(name)", app: app)
        }
        if screen.has(id: ID.ActiveSet.noExercises) {
            throw test.failure("\(name) has no exercises. Pick another template with TEMPLATE=<name>.", app: app)
        }
        guard started else { throw test.failure("The workout screen for \(name) never appeared", app: app) }
        RunReport.note("template", name)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.startedWorkout(template: name, start: start)
        return (name, start)
    }

    // MARK: - Sets and rest
    /// Logs the current set with the sheet's default weight and its default reps plus `extraReps`, then waits
    /// for the app to move on (rest, the next set or exercise, or the summary after the last set). Returns
    /// what it logged, as VoiceOver reads it.
    @discardableResult
    func logSet(extraReps: Int = 0) throws -> (reps: String, weight: String) {
        guard let before = app.screen().first(id: ID.ActiveSet.setCaption)?.text else {
            throw test.failure("No set caption on screen, so there is no set to log", app: app)
        }
        guard let logButton = app.buttonOnScreen(id: ID.ActiveSet.log) else {
            throw test.failure("No button to log \(before)", app: app)
        }
        logButton.tap()
        let saveButton = try test.require(app.buttons[ID.LogSet.save], "the save button in the log sheet", in: app)
        for _ in 0..<extraReps {
            // The reps have the focus, so their + is at the end of the field. It isn't an element of its own.
            app.descendants(matching: .any)[ID.LogSet.reps].coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        }
        let logged = try readLogSheet()
        saveButton.tap()

        // The set is logged once the sheet has finished closing.
        let moved = test.waitUntil(timeout: Timeout.ui) {
            let screen = app.screen()
            guard !screen.has(id: ID.LogSet.save) else { return false }
            return screen.has(id: ID.Rest.countdown) || isSummary(screen)
                || (screen.first(id: ID.ActiveSet.setCaption).map { $0.text != before } ?? false)
        }
        guard moved else { throw test.failure("\(before) didn't log after tapping the save button", app: app) }
        return logged
    }

    /// The set page's "Last time, 80 kg, 6 reps", or nil when it isn't showing.
    func lastTime() -> String? {
        app.screen().first(id: ID.ActiveSet.lastTime)?.label
    }

    /// Opens the log sheet, reads what it starts at, and closes it without logging.
    func loggingDefaults() throws -> (reps: String, weight: String) {
        guard let logButton = app.buttonOnScreen(id: ID.ActiveSet.log) else {
            throw test.failure("No button to log a set", app: app)
        }
        logButton.tap()
        try test.require(app.buttons[ID.LogSet.save], "the save button in the log sheet", in: app)
        let defaults = try readLogSheet()
        try test.require(app.buttons["Close"].firstMatch, "the log sheet's close button", in: app).tap()
        guard test.waitUntil(timeout: Timeout.ui, { !app.screen().has(id: ID.LogSet.save) }) else {
            throw test.failure("The log sheet didn't close", app: app)
        }
        return defaults
    }

    private func readLogSheet() throws -> (reps: String, weight: String) {
        let screen = app.screen()
        guard let reps = screen.first(id: ID.LogSet.reps), let weight = screen.first(id: ID.LogSet.weight) else {
            throw test.failure("The log sheet doesn't show the reps and the weight", app: app)
        }
        return (reps.value, weight.value)
    }

    var isResting: Bool { app.screen().has(id: ID.Rest.countdown) }

    /// Seconds left on the rest countdown, if it's showing. The ring's value is what VoiceOver says:
    /// "1 minute, 24 seconds left of 2 minutes".
    func restRemaining() -> Int? {
        guard let ring = app.screen().first(id: ID.Rest.countdown),
              let end = ring.value.firstRange(of: " left") else { return nil }
        let parts = ring.value[..<end.lowerBound].matches(of: /(\d+) (minute|second)/)
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0) { total, part in
            total + (Int(part.1) ?? 0) * (part.2 == "minute" ? 60 : 1)
        }
    }

    func skipRest() throws {
        try test.require(app.buttons[ID.Rest.skip], "the Skip button on the rest screen", in: app).tap()
        guard test.waitUntil(timeout: Timeout.ui, { !isResting }) else {
            throw test.failure("Tapping Skip didn't end the rest", app: app)
        }
    }

    /// Logs sets until `count` have been logged, skipping the rest between them. Leaves any rest that
    /// follows the last one running.
    func logSets(_ count: Int) throws {
        for index in 1...count {
            if isResting { try skipRest() }
            try logSet()
            if isSummary(app.screen()), index < count {
                throw test.failure("The template ran out of sets after \(index); pick a longer one with TEMPLATE=<name>", app: app)
            }
        }
    }

    // MARK: - Summary
    /// Waits for the summary sheet's first state after End. Returns seconds from `tapped` until it showed.
    func waitForSummary(after tapped: Date) throws -> TimeInterval {
        guard test.waitUntil(timeout: Timeout.ui, pollEvery: 0.5, { isSummary(app.screen()) }) else {
            throw test.failure("The summary didn't open after End", app: app)
        }
        return Date().timeIntervalSince(tapped)
    }

    /// Waits for saving to finish, reads the outcome, taps Done and waits for the workout list.
    func finishSummary() throws -> (saved: Bool, setsLogged: Int?, streakDay: Int?) {
        var screen: [ScreenElement] = []
        let done = test.waitUntil(timeout: Timeout.healthKit) {
            screen = app.screen(onScreenOnly: false)
            return screen.hasAny(ids: [ID.Summary.setsLogged, ID.Summary.notSaved])
        }
        guard done else { throw test.failure("The summary stayed on saving", app: app) }
        test.attachScreenshot("Watch summary")
        let setsLogged = screen.first(id: ID.Summary.setsLogged)
        let saved = setsLogged != nil
        let sets = setsLogged?.numbers.first
        let streakDay = screen.first(id: ID.Summary.streak)?.numbers.first

        let doneButton = app.buttons[ID.Summary.done]
        for _ in 0..<6 where !doneButton.isHittable { app.swipeUp() }
        try test.require(doneButton, "the summary's Done button", in: app).tap()
        guard test.waitUntil(timeout: Timeout.ui, { isTemplateList(app.screen()) }) else {
            throw test.failure("Done didn't return to the workout list", app: app)
        }
        return (saved, sets, streakDay)
    }

    /// The days in the workouts list's "13-day streak". Nil without one, and at 40 mm, which has no room for it.
    func listStreak() -> Int? {
        app.screen(onScreenOnly: false).first(id: ID.Workouts.streak)?.numbers.first
    }

    // MARK: - Unfinished workout
    /// The message of the screen that offers a workout from before the app closed, if it's showing.
    func unfinishedPrompt(_ screen: [ScreenElement]) -> ScreenElement? {
        screen.first(id: ID.UnfinishedWorkout.message)
    }

    func resumeUnfinishedWorkout() throws {
        try test.require(app.buttons[ID.UnfinishedWorkout.resume], "Resume on the unfinished workout screen", in: app).tap()
    }

    // MARK: - Screen checks
    func isTemplateList(_ screen: [ScreenElement]) -> Bool {
        templateRowCount(screen) > 0 && !isBlocking(screen)
    }

    /// Whether Log set stops short of the bottom edge. It touches the edge when watchOS gives the page no
    /// safe area, which also puts the exercise under the clock.
    func isLaidOutInSafeArea() -> Bool {
        guard let button = app.buttonOnScreen(id: ID.ActiveSet.log) else { return false }
        return button.frame.maxY + 4 < app.screenFrame.maxY
    }

    func isActiveWorkout(_ screen: [ScreenElement]) -> Bool {
        screen.hasAny(ids: [
            ID.ActiveSet.setCaption, ID.Rest.countdown, ID.Controls.pause, ID.Controls.resume, ID.Controls.endQuestion
        ])
    }

    /// The set count can sit below the fold, so the saved state is also recognised by the total time.
    func isSummary(_ screen: [ScreenElement]) -> Bool {
        screen.hasAny(ids: [ID.Summary.saving, ID.Summary.totalTime, ID.Summary.setsLogged, ID.Summary.notSaved])
    }

    /// Anything that has to be dealt with on the watch before a test can start from the list.
    private func isBlocking(_ screen: [ScreenElement]) -> Bool {
        unfinishedPrompt(screen) != nil || isActiveWorkout(screen) || isSummary(screen)
            || screen.has(id: ID.HealthAccess.message)
    }

    private func templateRow(named requested: String?) throws -> XCUIElement {
        if let requested {
            let row = app.buttons.matching(identifier: ID.Workouts.row(named: requested)).firstMatch
            for _ in 0..<10 where !row.isHittable { app.swipeUp() }
            guard row.exists else { throw test.failure("No template named \(requested) on the watch", app: app) }
            return row
        }
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", ID.Workouts.rowPrefix))
        guard let row = app.firstOnScreen(rows) else {
            throw test.failure("No template rows on the watch", app: app)
        }
        return row
    }
}
