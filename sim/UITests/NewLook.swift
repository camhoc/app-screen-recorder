import XCTest

/// The new Library look, for the front page's pictures and video. No rings: these are plain screens.
final class NewLook: GuideCase {
    /// Artwork is loaded from the internet the first time: open every page once before the take.
    private func ready() { quietStart(); pause(12) }

    /// One finger moving up steadily, so the page follows it without a flick.
    private func glide(from a: CGFloat = 0.8, to b: CGFloat = 0.2, speed: CGFloat = 170) {
        let s = app.coordinate(withNormalizedOffset: CGVector(dx: 0.03, dy: a))
        let e = app.coordinate(withNormalizedOffset: CGVector(dx: 0.03, dy: b))
        s.press(forDuration: 0.05, thenDragTo: e, withVelocity: XCUIGestureVelocity(rawValue: speed), thenHoldForDuration: 0.3)
    }

    /// Library: the top, then slowly down.
    func testLibrary() {
        ready()
        glide(speed: 700); glide(speed: 700); shot("library-down"); pause(6)      // loads the lower rows' covers
        app.terminate(); app.launch(); pause(8); quietStart(); pause(3)
        shot("library-top")
        step(1, "Library, slow scroll"); pause(1.5)
        glide(); glide(); pause(1)
        log("CUT"); shot("library-end")
    }

    /// The same scroll far too slowly: the Macs here draw few frames a second, so the video is sped up afterwards.
    func testScroll() {
        ready()
        glide(speed: 700); glide(speed: 700); pause(6)
        app.terminate(); app.launch(); pause(8); quietStart(); pause(3)
        step(1, "Library, very slow scroll"); pause(1)
        glide(from: 0.85, to: 0.1, speed: 30); pause(1)
        log("CUT"); shot("library-end")
    }

    /// From the Library into a game's page.
    func testGamePage() {
        ready()
        guard let g = find("Game Page", row: true) else { shot("missing"); return XCTFail("no Game Page") }
        press(g); pause(9); shot("warm")                                           // loads the page's art and text
        app.terminate(); app.launch(); pause(8); quietStart(); pause(3)
        step(1, "Open a game's page")
        tap("Game Page", row: true, then: 3.5)
        log("CUT"); shot("game-page")
        glide(speed: 300); pause(1.5); shot("game-page-down")
    }

    func testPages() {
        ready()
        for name in ["Store", "Settings", "Search"] {
            guard let t = find(name, exact: true, row: true) ?? find(name, exact: true) else { shot("missing-" + name); continue }
            press(t); pause(name == "Store" ? 14 : 4); shot("page-" + name.lowercased())
            if name == "Store", let on = find("Show installed") { press(on); pause(8); shot("page-store-installed") }
        }
        let field = app.searchFields.firstMatch
        if field.waitForExistence(timeout: 4) {
            field.tap(); pause(1); field.typeText("Portal"); pause(9); shot("search-typed")
            if app.keyboards.count > 0 { app.typeText("\n"); pause(5); shot("search-done") }
        }
    }

    /// The Store without the "sign in" line (nobody is signed in here).
    func testStore() {
        app.terminate(); app.launchEnvironment["MADEIRA_STORES_DESKTOP_BUTTON"] = "0"; app.launch(); pause(4)
        ready()
        guard let t = find("Store", exact: true) else { return XCTFail("no Store") }
        press(t); pause(5)
        if find("Open", exact: true) == nil, let on = find("Show installed") { press(on); pause(8) }
        shot("store-quiet")
    }

    func testSideways() {
        ready()
        XCUIDevice.shared.orientation = .landscapeLeft
        pause(6); shot("library-sideways")
        if let b = nodes().first(where: { $0.label == "Hide the sidebar" }) {
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: b.frame.midX, dy: b.frame.midY)).tap()
            pause(2); shot("library-sideways-wide")
        }
        XCUIDevice.shared.orientation = .portrait; pause(2)
    }
}
