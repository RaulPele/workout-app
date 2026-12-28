import XCTest

#if targetEnvironment(simulator)
private typealias ID = WatchAccessibilityID

/// Gets a new simulator ready for the other tests: allows Health access, unless the iPhone already passed it on, and
/// waits for the sample workouts to come from the iPhone, whose setup has to be done by then.
/// `run-device-tests.sh --simulator` runs it. On a real watch a person does this once.
final class SimulatorSetupTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSetUp() throws {
        let watch = RedesignedWatchApp(test: self)
        watch.app.launch()
        let review = XCUIApplication(bundleIdentifier: "com.apple.Carousel").buttons["UIA.Health.WatchAuthSheet.ReviewButton"]
        // Long, because the first start of a new simulator can keep Health waiting.
        _ = waitUntil(timeout: 300) {
            review.exists || watch.app.screen().hasAny(ids: [ID.Workouts.empty, ID.Workouts.loadError])
                || watch.isTemplateList(watch.app.screen())
        }
        if review.exists { try allowHealthAccess(in: watch.app) }

        // The list asks the iPhone for its workouts whenever it opens, so open it until they're there.
        let deadline = Date().addingTimeInterval(180)
        while Date() < deadline {
            if waitUntil(timeout: 15, { watch.isTemplateList(watch.app.screen()) }) { break }
            watch.app.launch()
        }
        try watch.launchToTemplateList()
        attachScreenshot("Ready")
    }

    /// The system's sheet, which belongs to Carousel, not the app: Review, then a page for writing and one for
    /// reading, each with a switch for everything above its Next or Done.
    @MainActor
    private func allowHealthAccess(in app: XCUIApplication) throws {
        let system = XCUIApplication(bundleIdentifier: "com.apple.Carousel")
        try scroll(to: system.buttons["UIA.Health.WatchAuthSheet.ReviewButton"], in: system).tap()
        for page in ["write", "read"] {
            idle(3) // for the page to open: both have the same switch
            try scroll(to: system.cells["UIA.Health.WatchAuthSheet.SwitchCellALL_REQUESTED_DATA"], in: system).tap()
            attachScreenshot("Health access to \(page)")
            try scroll(to: system.cells["UIA.Health.WatchAuthSheet.ConfigureCell.Button"], in: system).tap()
        }

        // From watchOS 27 on, another page asks how much of the past to share.
        let question = labelled("How much", in: system)
        _ = waitUntil(timeout: Timeout.ui) { question.exists || !app.screen().has(id: ID.HealthAccess.message) }
        if question.exists {
            try scroll(to: labelled("Full History", in: system), in: system).tap()
            attachScreenshot("Health history")
            try scroll(to: system.cells["UIA.Health.WatchAuthSheet.TimeBoundedDone.Button"], in: system).tap()
        }
        guard waitUntil(timeout: Timeout.ui, { !app.screen().has(id: ID.HealthAccess.message) }) else {
            throw failure("The app still has no Health access", app: app)
        }
    }

    @MainActor
    private func labelled(_ start: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", start)).firstMatch
    }

    /// Rows only exist while they're on screen, and a swipe can jump past one on a small watch. These drags are short
    /// and stop where they end.
    @MainActor
    private func scroll(to element: XCUIElement, in app: XCUIApplication) throws -> XCUIElement {
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
        let middle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        for _ in 0..<20 where !(element.exists && element.isHittable) {
            bottom.press(forDuration: 0.05, thenDragTo: middle, withVelocity: .slow, thenHoldForDuration: 0.2)
        }
        return try require(element, "\(element)", in: app)
    }
}
#endif
