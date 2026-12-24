import XCTest

/// Drives the no-games Madeira app and logs every tap (time, place, size), so the videos can show a tap
/// ring at the right moment: the simulator's own recording doesn't show touches.
class GuideCase: XCTestCase {
    let app = XCUIApplication(bundleIdentifier: "com.willfaust.madeora.uisim")

    override func setUp() {
        continueAfterFailure = true
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        let f = app.windows.firstMatch.frame
        log("SCREEN \(f.width) \(f.height)")
        pause(3)
    }

    func log(_ s: String) {
        print(String(format: "GUIDE %.3f ", Date().timeIntervalSince1970) + s)
        fflush(stdout)
    }

    func pause(_ s: Double) { Thread.sleep(forTimeInterval: s) }

    /// Starts a guide step; the video is cut here.
    func step(_ n: Int, _ title: String) { log("STEP \(n) \(title)") }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
        let t = XCTAttachment(string: app.debugDescription)
        t.name = name + "-tree"; t.lifetime = .keepAlways; add(t)
    }

    /// Any on-screen element whose label is, or starts with, the text.
    func find(_ label: String, exact: Bool = false) -> XCUIElement? {
        let p = exact ? NSPredicate(format: "label ==[c] %@", label) : NSPredicate(format: "label BEGINSWITH[c] %@", label)
        for q in [app.buttons, app.cells, app.switches, app.staticTexts, app.otherElements] {
            for e in q.matching(p).allElementsBoundByIndex.prefix(8) where e.exists && e.isHittable { return e }
        }
        return nil
    }

    /// Scrolls slowly until the text is clear of the floating bars.
    func reveal(_ label: String, exact: Bool = false, tries: Int = 14) -> XCUIElement? {
        let h = app.windows.firstMatch.frame.height
        for _ in 0..<tries {
            if let e = find(label, exact: exact), e.frame.midY > 120, e.frame.midY < h - 130 { return e }
            drag(up: true)
        }
        return find(label, exact: exact)
    }

    func drag(up: Bool, by d: CGFloat = 0.32) {
        let w = app.windows.firstMatch
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.66 : 0.34))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.66 - d : 0.34 + d))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: .slow, thenHoldForDuration: 0.15)
    }

    @discardableResult
    func tap(_ label: String, exact: Bool = false, hold: Double = 0, then wait: Double = 1.6) -> Bool {
        guard let e = reveal(label, exact: exact) else {
            log("MISSING \(label)"); shot("missing-\(label)"); XCTFail("no \(label)"); return false
        }
        let f = e.frame
        pause(0.9)                                       // time to read the screen before the tap
        log("TAP \(f.minX) \(f.minY) \(f.width) \(f.height) \(hold) \(label)")
        let c = e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        if hold > 0 { c.press(forDuration: hold) } else { c.tap() }
        log("TAPPED \(label)")
        pause(wait)
        return true
    }

    func back() {
        if app.navigationBars.buttons.firstMatch.exists { app.navigationBars.buttons.firstMatch.tap() }
        pause(1)
    }

    /// Past the first-run setup and any message box, without recording it as a step.
    func quietStart() {
        for _ in 0..<8 {
            var hit = false
            for l in ["Skip setup", "I'll do this later", "Set up later", "Not now", "Not Now", "Close", "OK", "Done", "Don’t Allow"] {
                if let e = find(l, exact: true) { e.tap(); pause(1); hit = true; break }
            }
            if !hit { break }
        }
        log("READY")
    }
}
