import XCTest

#if targetEnvironment(simulator)
private typealias ID = PhoneWorkoutAccessibilityID

/// Gets a new simulator ready for the other tests: past the welcome screen, Health access, and the sample workouts.
/// `run-device-tests.sh --simulator` runs it first. On a real iPhone a person does this once.
final class SimulatorSetupTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSetUp() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try passFirstScreens(of: driver.app)
        try addSampleWorkouts(in: driver.app)

        // Relaunching closes the Account sheet.
        driver.app.launch()
        try driver.openHome()
        try passHealthAlert(with: driver)
    }

    /// The welcome screen, then Health access.
    @MainActor
    private func passFirstScreens(of app: XCUIApplication) throws {
        app.launch()
        let homeTab = app.tabBars.buttons["Home"]
        let getStarted = app.buttons["Get started"]
        let authorize = app.buttons["Authorize"]
        let signIn = app.buttons.containing("Sign in with Apple").firstMatch
        // The app opens by asking Health whether it has access. The first start of a new simulator keeps Health itself
        // waiting for the system, about two minutes on a busy Mac.
        let ready = waitUntil(timeout: 300) {
            homeTab.exists || getStarted.exists || authorize.exists || signIn.exists
        }
        guard ready else { throw failure("The app never got past its loading screen", app: app) }
        guard !signIn.exists else {
            throw failure("The app asks to sign in, which the setup can't do. Test a branch where signing in is optional.", app: app)
        }
        // A tap right after the launch can be ignored.
        for _ in 0..<4 where getStarted.exists {
            idle(2)
            getStarted.tap()
            _ = waitUntil(timeout: Timeout.short) { authorize.exists || homeTab.exists }
        }
        guard !homeTab.exists else { return }

        // The sheet's wording depends on the iOS version, and so does where Allow is: at the top, or below all the switches.
        let everything = app.cells["UIA.Health.AuthSheet.AllCategoryButton"]
        try openHealthSheet(of: app, with: authorize, showing: everything)
        everything.tap()
        let allow = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == 'UIA.Health.Allow.Button' OR label == 'Allow'")).firstMatch
        try scroll(to: allow, "Allow on the Health access sheet", in: app).tap()

        // From iOS 27 on, a second page asks how much of the past to share.
        let allHistory = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'All Recorded Data'")).firstMatch
        guard waitUntil(timeout: Timeout.healthKit, { homeTab.exists || allHistory.exists }) else {
            throw failure("Nothing came after allowing Health access", app: app)
        }
        if allHistory.exists {
            allHistory.tap()
            try require(app.buttons.matching(NSPredicate(format: "label == 'Allow' AND enabled == YES")).firstMatch, "Allow under the history choice", in: app).tap()
        }
        try require(homeTab, "the tabs after allowing Health access", in: app)
    }

    /// Taps Authorize until Health's sheet is there. On a new simulator Health can give up after some seconds without
    /// showing it. The app then offers Authorize again, like it would to a person.
    @MainActor
    private func openHealthSheet(of app: XCUIApplication, with authorize: XCUIElement, showing sheet: XCUIElement) throws {
        for attempt in 1...3 {
            try require(authorize, "Authorize", in: app).tap()
            idle(2) // for the button to turn into its spinner
            _ = waitUntil(timeout: 2 * Timeout.healthKit) { sheet.exists || (authorize.exists && authorize.isEnabled) }
            if sheet.exists { return }
            RunReport.note("health_sheet", "didn't open on try \(attempt)")
        }
        throw failure("Health's access sheet didn't open", app: app)
    }

    /// With the developer screen, which only debug builds have.
    @MainActor
    private func addSampleWorkouts(in app: XCUIApplication) throws {
        try require(app.buttons["Account"].firstMatch, "Account", in: app).tap()
        try scroll(to: app.buttons.containing("Developer,").firstMatch, "the Developer row", in: app).tap()
        try scroll(to: app.buttons["Add sample workouts"], "Add sample workouts", in: app).tap()
        try require(app.staticTexts.containing("They sync to your Apple Watch").firstMatch, "the sample workouts being added", in: app)
        attachScreenshot("Sample workouts")
    }

    /// The first workout on an iPhone makes the system point out its Health data settings: up to iOS 26 with an alert
    /// some seconds in, over the workout's top buttons, and from iOS 27 on by going to Settings. Starts a workout for
    /// it and discards that again.
    @MainActor
    private func passHealthAlert(with driver: PhoneWorkoutDriver) throws {
        try require(driver.startButton, "Start on Home", in: driver.app).tap()
        try require(driver.element(ID.end), "the first workout", in: driver.app, timeout: Timeout.healthKit)
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        _ = waitUntil(timeout: 30) { driver.dismissHealthAlert() || settings.state == .runningForeground }
        driver.app.activate()
        idle(3) // a tap while the app is still coming forward can be ignored
        try driver.tapBelowBanners(driver.element(ID.end))
        try require(driver.element(ID.discardWorkout), "Discard", in: driver.app).tap()
        try require(driver.startButton, "Start on Home after discarding", in: driver.app)
        attachScreenshot("Ready")
    }

    @MainActor
    private func scroll(to element: XCUIElement, _ description: String, in app: XCUIApplication) throws -> XCUIElement {
        _ = element.waitForExistence(timeout: Timeout.short)
        for _ in 0..<8 where !(element.exists && element.isHittable) { app.swipeUp() }
        return try require(element, description, in: app)
    }
}
#endif
