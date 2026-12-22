import XCTest

// MARK: - Controls page
/// The Controls page, to the left of the main workout page: End, and Pause or Resume. Pausing, resuming
/// or the session starting to run sends the pager back to the main page.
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

    /// Taps End on the Controls page. Returns when it was tapped.
    @discardableResult
    func endWorkout() throws -> Date {
        try show()
        try tap(ID.end, "End")
        return Date()
    }

    // MARK: - Private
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
