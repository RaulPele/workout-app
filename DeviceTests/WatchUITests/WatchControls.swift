import XCTest

// MARK: - Controls page
/// The Controls page, to the left of the main workout page: End, and Pause or Resume. Pausing, resuming
/// or the session starting to run sends the pager back to the main page.
///
/// End asks whether to save a workout with no sets, or one shorter than 2 minutes.
@MainActor
struct WatchControls {
    let app: XCUIApplication
    let test: XCTestCase

    private typealias ID = WatchAccessibilityID.Controls

    /// Swipes to the Controls page if it isn't showing.
    func show() throws {
        if isShowing(app.screen()) { return }
        app.swipeRight()
        guard test.waitUntil(timeout: Timeout.short, { isShowing(app.screen()) }) else {
            throw test.failure("Swiping right didn't open the Controls page", app: app)
        }
    }

    /// Waits until HealthKit reports the session as running, shown by Resume turning into Pause. Leaves the pager on the main workout page.
    func waitUntilRunning() throws {
        let running = test.waitUntil(timeout: Timeout.healthKit, pollEvery: 2) {
            let screen = app.screen()
            if screen.has(id: ID.pause) { return true }
            if !screen.has(id: ID.resume) { app.swipeRight() }
            return false
        }
        guard running else {
            throw test.failure("The workout never started running: Controls kept showing Resume", app: app)
        }
        app.swipeLeft()
    }

    func pause() throws {
        try tap(ID.pause, "Pause")
        guard test.waitUntil(timeout: Timeout.ui, { !app.screen().has(id: ID.pause) }) else {
            throw test.failure("Tapping Pause didn't pause the workout", app: app)
        }
    }

    func resume() throws {
        try show()
        try tap(ID.resume, "Resume")
        guard test.waitUntil(timeout: Timeout.ui, { !app.screen().has(id: ID.resume) }) else {
            throw test.failure("Tapping Resume didn't resume the workout", app: app)
        }
    }

    /// Taps End on the Controls page, then Save if the app asks whether to keep the workout. Returns when
    /// the last of them was tapped.
    @discardableResult
    func endWorkout() throws -> Date {
        guard try tapEnd() else { return Date() }
        return try answerQuestion(ID.save, "Save")
    }

    /// Taps Save in the question, once `tapEnd()` has brought it up.
    func saveFromQuestion() throws {
        try answerQuestion(ID.save, "Save")
    }

    /// Taps End, expects the question, and taps Discard.
    func discardWorkout() throws {
        guard try tapEnd() else {
            throw test.failure("End didn't ask whether to save the workout, so it was saved", app: app)
        }
        try answerQuestion(ID.discard, "Discard")
    }

    /// Taps End, expects the question, and closes it, which goes back to the workout.
    func tapEndThenKeepGoing() throws {
        guard try tapEnd() else {
            throw test.failure("End didn't ask whether to save the workout, so it was saved", app: app)
        }
        try test.require(app.buttons["Close"].firstMatch, "the question's close button", in: app).tap()
        guard test.waitUntil(timeout: Timeout.ui, { !isAsking(app.screen()) }) else {
            throw test.failure("The question didn't close", app: app)
        }
    }

    /// Taps End and waits for what comes next. Returns whether the app asks what to do with the workout;
    /// if not, the workout has ended.
    func tapEnd() throws -> Bool {
        try show()
        try tap(ID.end, "End")
        var asks = false
        let moved = test.waitUntil(timeout: Timeout.ui) {
            let screen = app.screen()
            asks = isAsking(screen)
            return asks || hasEnded(screen)
        }
        guard moved else { throw test.failure("Tapping End neither ended the workout nor asked", app: app) }
        return asks
    }

    // MARK: - Private
    private func isAsking(_ screen: [ScreenElement]) -> Bool {
        screen.has(id: ID.endQuestion)
    }

    private func hasEnded(_ screen: [ScreenElement]) -> Bool {
        typealias Summary = WatchAccessibilityID.Summary
        return screen.hasAny(ids: [Summary.saving, Summary.totalTime, Summary.setsLogged, Summary.notSaved])
    }

    @discardableResult
    private func answerQuestion(_ id: String, _ name: String) throws -> Date {
        let button = app.buttons[id]
        // At large text sizes Discard is below the fold.
        for _ in 0..<3 where !button.isHittable { app.swipeUp() }
        try test.require(button, "\(name) in the question End asks", in: app).tap()
        return Date()
    }

    private func isShowing(_ screen: [ScreenElement]) -> Bool {
        screen.hasAny(ids: [ID.pause, ID.resume])
    }

    private func tap(_ id: String, _ name: String) throws {
        try show()
        guard let button = app.buttonOnScreen(id: id) else {
            throw test.failure("No \(name) button on the Controls page", app: app)
        }
        button.tap()
    }
}
