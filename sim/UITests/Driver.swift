import XCTest

// notify.h has no Swift module.
@_silgen_name("notify_post") private func notify_post(_ name: UnsafePointer<CChar>) -> UInt32
@_silgen_name("notify_register_check") private func notify_register_check(_ name: UnsafePointer<CChar>, _ token: UnsafeMutablePointer<Int32>) -> UInt32
@_silgen_name("notify_set_state") private func notify_set_state(_ token: Int32, _ state: UInt64) -> UInt32
@_silgen_name("notify_get_state") private func notify_get_state(_ token: Int32, _ state: UnsafeMutablePointer<UInt64>) -> UInt32

/// Drives the no-games Madeira app and logs every tap (time, place, size), so the videos can show a tap
/// ring at the right moment: the simulator's own recording doesn't show touches.
class GuideCase: XCTestCase {
    let app = XCUIApplication(bundleIdentifier: "com.willfaust.madeora.uisim")

    var screen = CGRect(x: 0, y: 0, width: 402, height: 874)

    override func setUp() {
        continueAfterFailure = true
        if ProcessInfo.processInfo.environment["GUIDE_SIDEWAYS"] == "1" { XCUIDevice.shared.orientation = .landscapeLeft }
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
        turn()
        log("SCREEN \(screen.width) \(screen.height)")
        pause(3)
    }

    /// Holds the iPad sideways: the simulator can miss the first turn, so look at the app's own size and turn again.
    func turn() {
        screen = app.frame
        guard ProcessInfo.processInfo.environment["GUIDE_SIDEWAYS"] == "1" else { return }
        for _ in 0..<4 where screen.width < screen.height {
            XCUIDevice.shared.orientation = .portrait; pause(1); XCUIDevice.shared.orientation = .landscapeLeft; pause(3)
            screen = app.frame; log("TURNED \(screen.width) \(screen.height)")
        }
    }

    func log(_ s: String) {
        print(String(format: "GUIDE %.3f ", Date().timeIntervalSince1970) + s)
        fflush(stdout)
    }

    func pause(_ s: Double) { Thread.sleep(forTimeInterval: s) }

    /// Starts a guide step; the video is cut here.
    func step(_ n: Int, _ title: String) { slow(true); log("STEP \(n) \(title)") }

    private(set) var isSlow = false

    /// The simulator's own Slow Animations switch: everything moves ten times slower. These Macs draw few frames a
    /// second, so the motion is recorded slowly and sped up afterwards (kit/smooth.py).
    func slow(_ on: Bool) {
        let name = "com.apple.UIKit.SimulatorSlowMotionAnimationState"
        var token: Int32 = 0, state: UInt64 = 9
        let a = notify_register_check(name, &token), b = notify_set_state(token, on ? 1 : 0), c = notify_post(name)
        _ = notify_get_state(token, &state)
        isSlow = on
        log("SLOW \(on) \(a) \(b) \(c) state \(state)")
    }

    struct Node { let label: String, frame: CGRect, type: XCUIElement.ElementType, on: Bool }

    /// Everything on the screen, read in one go (asking for elements one by one is very slow).
    func nodes() -> [Node] {
        guard let root = try? app.snapshot() else { return [] }
        var out: [Node] = []
        func walk(_ s: XCUIElementSnapshot) {
            let l = s.label.isEmpty ? (s.value as? String ?? "") : s.label
            if !l.isEmpty { out.append(Node(label: l, frame: s.frame, type: s.elementType, on: s.isSelected)) }
            s.children.forEach(walk)
        }
        walk(root)
        return out
    }

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
        let list = nodes().map { "\($0.type.rawValue) [\(Int($0.frame.minX)) \(Int($0.frame.minY)) \(Int($0.frame.width)) \(Int($0.frame.height))]\($0.on ? " *" : "") \($0.label)" }
        let t = XCTAttachment(string: list.joined(separator: "\n"))
        t.name = name + "-list"; t.lifetime = .keepAlways; add(t)
    }

    /// The on-screen element whose label is, or else starts with, the text. Buttons, rows and switches come before plain text.
    /// row: only things that can be tapped (a Settings row, not a status line of the same name).
    /// under: the first match below that text.
    func find(_ label: String, exact: Bool = false, row: Bool = false, under: String? = nil) -> Node? {
        let want = label.lowercased().replacingOccurrences(of: "\u{2019}", with: "'")
        let all = nodes()
        let floor = under.map { u in all.first { $0.label.hasPrefix(u) }?.frame.maxY ?? .infinity } ?? 0
        let hits = all.filter {
            let l = $0.label.lowercased().replacingOccurrences(of: "\u{2019}", with: "'")
            return (exact ? l == want : l.hasPrefix(want)) && $0.frame.width > 1 && screen.contains(CGPoint(x: $0.frame.midX, y: $0.frame.midY))
                && $0.type != .application && $0.type != .window && $0.frame.minY >= floor
                && (!row || [.button, .cell, .switch].contains($0.type))
        }
        // The held cover's menu lies over the page, which has a Game Page button too: the menu comes last.
        func pick(_ list: [Node]) -> Node? { (label == "Game Page" ? list.reversed() : list).first { [.button, .cell, .switch, .tab].contains($0.type) } ?? list.first }
        return pick(hits.filter { $0.label.count == label.count }) ?? pick(hits)
    }

    /// Where the finger goes: a switch's row only reacts on the switch itself, at its right end.
    func target(_ n: Node) -> CGRect {
        guard n.type == .switch, n.frame.width > 150 else { return n.frame }
        return CGRect(x: n.frame.maxX - 77, y: n.frame.midY - 14, width: 63, height: 28)
    }

    func press(_ n: Node, hold: Double = 0) {
        let r = target(n)
        let c = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: r.midX, dy: r.midY))
        if hold > 0 { c.press(forDuration: hold) } else { c.tap() }
    }

    /// Scrolls slowly until the text is clear of the floating bars.
    func reveal(_ label: String, exact: Bool = false, row: Bool = false, under: String? = nil, tries: Int = 14) -> Node? {
        let isTab = ["Library", "Store", "Downloads", "Settings", "Search", "Add a Game", "JIT and Memory+", "Browse", "On My iPhone", "On My iPad"].contains(label)
        for _ in 0..<tries {
            if let e = find(label, exact: exact, row: row, under: under) {
                if e.frame.midY > 120, e.frame.midY < screen.height - 130 { return e }
                if isTab { return e }      // the bars themselves, not a row behind them
            }
            let before = nodes().map(\.frame.minY)
            drag(up: true)
            if nodes().map(\.frame.minY) == before { break }           // the end of the list
        }
        return find(label, exact: exact, row: row, under: under)
    }

    /// Rows of that panel: its title leaves the screen with the first drag.
    static let panel: Set<String> = ["Game settings", "Fix this game", "Display", "Controls", "Fixes", "Steam Cloud", "Achievements", "Game files", "Mods", "Advanced"]

    func drag(up: Bool, by part: CGFloat = 0.32) {
        // On an iPad held sideways a game's settings are a panel of their own at the right.
        let x = screen.width > 900 && nodes().contains { Self.panel.contains($0.label) && $0.frame.minX > screen.width * 0.6 } ? 0.82 : 0.5
        if isSlow {
            let d = max(part, 0.3), a = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: up ? 0.82 : 0.82 - d))
            let b = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: up ? 0.82 - d : 0.82))
            log("DRAG \(d)")
            a.press(forDuration: 0.05, thenDragTo: b, withVelocity: XCUIGestureVelocity(rawValue: 50), thenHoldForDuration: 0.4)
            log("DRAGGED")
            return
        }
        let d = part
        let a = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: up ? 0.66 : 0.34))
        let b = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: up ? 0.66 - d : 0.34 + d))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: .slow, thenHoldForDuration: 0.15)
    }

    @discardableResult
    func tap(_ label: String, exact: Bool = false, row: Bool = false, under: String? = nil, hold: Double = 0, then wait: Double = 1.6) -> Bool {
        guard let e = reveal(label, exact: exact, row: row, under: under) else {
            log("MISSING \(label)"); shot("missing-\(label)"); XCTFail("no \(label)"); return false
        }
        let f = target(e)
        pause(0.9)                                       // time to read the screen before the tap
        log("TAP \(f.minX) \(f.minY) \(f.width) \(f.height) \(hold) \(label)")
        press(e, hold: hold)
        log("TAPPED \(label)")
        pause(isSlow ? wait + 7 : wait)
        return true
    }

    /// A tap on a place: the floating button in a game reports the whole screen as its frame.
    func tap(at p: CGPoint, size: CGFloat = 46, _ name: String, then wait: Double = 3) {
        pause(0.9); log("TAP \(p.x - size / 2) \(p.y - size / 2) \(size) \(size) 0.0 \(name)")
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y)).tap()
        log("TAPPED \(name)"); pause(isSlow ? wait + 7 : wait)
    }

    /// Starts the next clip from a freshly opened app, walking quietly (no ring, not in a clip) to where it begins.
    /// A tap that failed in one step can't spoil the next one.
    func fresh(_ path: String..., demo: String = "") {
        log("CUT"); slow(false)
        app.terminate(); app.launchEnvironment["GUIDE_DEMO"] = demo; app.launch()
        _ = app.wait(for: .runningForeground, timeout: 30)
        turn(); pause(3)
        // With no path the example screen itself is wanted: its own "Not Now" or "Close" must stay.
        if demo.isEmpty || !path.isEmpty { quietStart() }
        for label in path {
            guard let e = reveal(label, exact: label == "JIT", row: label != "Library") else { log("NOWAY \(label)"); shot("noway-\(label)"); return }
            press(e, hold: label == "Fallout: New Vegas" ? 1.2 : 0); pause(1.4)
            // A tap while the cover's menu still opens can be lost: the menu's own words are still there then.
            if label == "Game Page", let again = find("Game Page"), find("Uninstall", exact: true) != nil { press(again, hold: 0); pause(1.4) }
        }
        pause(0.4)
    }

    /// Waits until the text shows (a start screen's next line can take half a minute).
    @discardableResult
    func wait(_ label: String, _ seconds: Double = 60) -> Bool {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end { if find(label) != nil { return true }; pause(1) }
        log("NEVER \(label)"); shot("never-\(label)"); return false
    }

    /// Shows the rest of a page: slow drags to its end (at most n).
    func scroll(_ n: Int) {
        guard isSlow else { for _ in 0..<n { drag(up: true); pause(0.7) }; return }
        var left = CGFloat(n) * 0.32
        while left > 0.05 { drag(up: true, by: min(left, 0.66)); left -= 0.66; pause(0.3) }
        pause(2)
    }

    /// The round back button at the top left.
    func back() {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 38, dy: 84)).tap()
        pause(0.8)
    }

    /// Past the first-run setup and any message box, without recording it as a step.
    func quietStart() {
        let ways = ["Skip setup", "I'll do this later", "Set up later", "Not now", "Not Now", "Close", "OK", "Done", "Don't Allow"]
        for _ in 0..<8 {
            guard let e = nodes().first(where: { n in
                ways.contains(n.label.replacingOccurrences(of: "\u{2019}", with: "'")) && n.type == .button && n.frame.width > 1 }) else { break }
            log("SKIP \(e.label)"); press(e); pause(1.2)
        }
        log("READY")
    }
}
