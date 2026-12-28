import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

// MARK: - PhoneWorkoutDriver
/// Drives a workout on the iPhone: starting it, logging, the bar above the tabs, and ending. Assumes the
/// iPhone app was set up and Health access was granted once.
@MainActor
struct PhoneWorkoutDriver {
    let phone: PhoneApp
    let test: XCTestCase

    var app: XCUIApplication { phone.app }

    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    /// A notification that comes down from the top of the screen, from any app.
    var banner: XCUIElement {
        springboard.descendants(matching: .any)["NotificationShortLookView"].firstMatch
    }

    init(test: XCTestCase) {
        self.phone = PhoneApp(test: test)
        self.test = test
        // The first workout ever brings up the system's alert that workout apps can read Health data while the
        // iPhone is locked. Left to itself, the test runner answers it with Settings, which leaves the app.
        _ = test.addUIInterruptionMonitor(withDescription: "Health and Fitness Data") { alert in
            guard alert.buttons["OK"].exists else { return false }
            alert.buttons["OK"].tap()
            return true
        }
    }

    // MARK: - Starting
    /// Brings the app forward on Home, with nothing over it. Fails if a workout is already running, because
    /// it could be a real one.
    func openHome() throws {
        app.activate()
        let homeTab = app.tabBars.buttons["Home"]
        let ready = test.waitUntil(timeout: Timeout.ui) {
            phone.closeWorkoutComplete()
            return homeTab.exists && homeTab.isHittable || app.buttons["Authorize"].exists || isOpen
        }
        guard ready, !app.buttons["Authorize"].exists else {
            throw test.failure("The tabs never appeared. Open the app once and check that it has Health access.", app: app)
        }
        guard !isOpen, !element(ID.bar).exists else {
            throw test.failure("A workout is already running on the iPhone. End it first, then rerun.", app: app)
        }
        homeTab.tap()
    }

    /// Home's Start button. Before the first workout ever it's another one, under the egg, without the identifier.
    var startButton: XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier == %@ OR label BEGINSWITH 'Start '", ID.startOnHome)).firstMatch
    }

    /// Starts Home's "Up next" and returns its name.
    func startFromHome() throws -> String {
        let start = try test.require(startButton, "Start on Home", in: app)
        let name = String(start.label.dropFirst("Start ".count))
        start.tap()
        try waitForStart()
        return name
    }

    /// Home's "Up next", without starting it.
    func upNextName() throws -> String {
        let start = try test.require(startButton, "Start on Home", in: app)
        return String(start.label.dropFirst("Start ".count))
    }

    /// Opens the workout from the Workouts tab and starts it there.
    func startFromDetail(of template: String) throws {
        let workoutsTab = app.tabBars.buttons["Workouts"]
        workoutsTab.tap()
        let start = element(ID.startOnDetail)
        if start.waitForExistence(timeout: 2) { workoutsTab.tap() } // a detail was left open

        // Up to the comma after the name: a workout called "A" isn't the Account button.
        let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(template), ")).firstMatch
        try test.require(row, "\(template) in Workouts", in: app).tap()
        try test.require(start, "Start Workout on \(template)", in: app).tap()
        try waitForStart()
    }

    private func waitForStart() throws {
        guard test.waitUntil(timeout: Timeout.healthKit, pollEvery: 0.5, { isOpen }) else {
            throw test.failure("The workout screen never opened", app: app)
        }
        // A failed start opens the same screen, then says so.
        test.idle(3)
        dismissHealthAlert()
        guard !element(ID.failedAction).exists else {
            throw test.failure("The workout couldn't start", app: app)
        }
    }

    /// Taps OK in the alert the first workout ever brings up, if it's there. The handler above misses it: taps by
    /// position don't set it off, and the alert isn't always one to XCUITest. Returns whether it was there.
    @discardableResult
    func dismissHealthAlert() -> Bool {
        guard springboard.staticTexts["Health and Fitness Data"].exists else { return false }
        springboard.buttons["OK"].firstMatch.tap()
        return true
    }

    // MARK: - After a crash
    /// Brings the app forward after it crashed during a workout, and gets back into it: it either carries on by
    /// itself, or is offered as unfinished. Returns which.
    func returnAfterCrash() throws -> String {
        app.activate()
        let resume = element(ID.resumeUnfinished)
        guard test.waitUntil(timeout: Timeout.healthKit, { isOpen || resume.exists }) else {
            throw test.failure("The workout wasn't there after the crash", app: app)
        }
        test.idle(2) // a tap right after the app comes forward can be ignored
        if isOpen { return "carried on by itself" }
        test.attachScreenshot("Unfinished workout")
        resume.tap()
        try waitForStart()
        return "offered as unfinished"
    }

    // MARK: - Workout
    /// Seconds in the workout's clock ("2 minutes, 43 seconds") or the rest's countdown ("43 seconds left of
    /// 1 minute, 30 seconds").
    func seconds(in id: String) -> TimeInterval? {
        let units: [(name: String, seconds: Int)] = [("hour", 3600), ("minute", 60), ("second", 1)]
        let parts = value(of: id).prefix(upTo: " left of").split(separator: ",").compactMap { part -> Int? in
            guard let number = part.split(whereSeparator: { !$0.isNumber }).first.flatMap({ Int($0) }),
                  let unit = units.first(where: { part.contains($0.name) }) else { return nil }
            return number * unit.seconds
        }
        return parts.isEmpty ? nil : TimeInterval(parts.reduce(0, +))
    }

    /// Whether the workout is up, full screen.
    var isOpen: Bool {
        element(ID.end).exists
    }

    /// "3 of 17 sets" as 3 and 17.
    func sets() throws -> (logged: Int, total: Int) {
        let numbers = app.screen().first(id: ID.setsBar)?.numbers ?? []
        guard numbers.count == 2 else { throw test.failure("The workout doesn't show how many sets are logged", app: app) }
        return (numbers[0], numbers[1])
    }

    func value(of id: String) -> String {
        element(id).value as? String ?? ""
    }

    /// Taps − or + of the weight or the reps. Unfocused, each is one element, so it goes by position.
    func step(_ id: String, up: Bool) {
        element(id).coordinate(withNormalizedOffset: CGVector(dx: up ? 0.86 : 0.14, dy: 0.5)).tap()
    }

    /// Logs the set, by the number it has in the whole workout, and waits until it counts.
    func logSet(number: Int) throws {
        // The button ignores taps for half a second after it changes, so a tap can need repeating.
        let logged = test.waitUntil(timeout: Timeout.ui, pollEvery: 0.7) {
            if let count = app.screen().first(id: ID.setsBar)?.numbers.first, count >= number { return true }
            if !isOpen { return true } // the last set ends the workout
            let button = element(ID.logSet)
            if button.exists, button.isHittable { button.tap() }
            return false
        }
        guard logged else { throw test.failure("Set \(number) wasn't logged", app: app) }
        if number == 1 { allowNotifications() }
    }

    /// The first rest ever asks whether the app may send notifications, for the rest alert.
    private func allowNotifications() {
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 3) { allow.tap() }
    }

    func skipRestIfNeeded() throws {
        let skip = element(ID.skipRest)
        guard skip.exists else { return }
        let skipped = test.waitUntil(timeout: Timeout.ui, pollEvery: 0.7) {
            guard skip.exists else { return true }
            skip.tap()
            return false
        }
        guard skipped else { throw test.failure("Skip didn't end the rest", app: app) }
    }

    /// Waits for Workout complete, which only shows once the session is saved.
    func waitForWorkoutComplete() throws {
        guard test.waitUntil(timeout: Timeout.healthKit, { phone.closeWorkoutComplete() }) else {
            throw test.failure("Workout complete never showed up after the workout", app: app)
        }
    }

    /// Taps something in the top part of the screen, once no notification is in the way: a tap that lands on
    /// one opens the app it came from. One can still arrive in between, so Do Not Disturb should be on too.
    func tapBelowBanners(_ element: XCUIElement) throws {
        guard banner.waitForNonExistence(timeout: Timeout.ui) else {
            throw test.failure("A notification covers the app. Turn on Do Not Disturb, then rerun.", app: app)
        }
        element.tap()
    }

    func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }
}

private extension String {
    /// Everything before `text`, or all of it when it isn't there.
    func prefix(upTo text: String) -> Substring {
        self[..<(range(of: text)?.lowerBound ?? endIndex)]
    }
}
