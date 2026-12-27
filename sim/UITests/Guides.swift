import XCTest

/// One test per guide. Each step() starts a new clip; fresh() ends the one before it.
final class Guides: GuideCase {
    override func tearDown() { log("END"); slow(false); super.tearDown() }

    private let game = "Fallout: New Vegas"

    /// Runs first: the setup shows until it is finished or skipped.
    func testGuide01() {
        if find("Get started") == nil {     // another test skipped the welcome page already
            app.terminate(); app.launchArguments = ["-madeiraOnboardingRevision", "0"]; app.launch()
            _ = app.wait(for: .runningForeground, timeout: 30); turn(); pause(3)
        }
        step(3, "First open: tap Get started")
        shot("g01-0"); tap("Get started"); shot("g01-1")
        for i in 2..<8 {
            guard let e = ["I'll do this later", "Not now", "Skip", "Continue", "Done"].compactMap({ find($0) }).first else { break }
            tap(e.label, exact: true); shot("g01-\(i)")
        }
    }

    func testGuide02() {
        fresh("Settings")
        step(1, "Settings › Steam and Dock › Sign in to Steam")
        tap("Steam and Dock"); shot("g02-1")
        tap("Sign in to Steam"); shot("g02-2")
        step(2, "Pick Password or QR code")
        pause(1.2); tap("QR code"); shot("g02-3")
        tap("Password"); shot("g02-4"); pause(1)
    }

    func testGuide03() {
        fresh()
        step(1, "Touch and hold the cover, then tap Game Page")
        tap(game, hold: 1.2); shot("g03-0")
        tap("Game Page"); shot("g03-1")
        fresh(game, "Game Page")
        step(2, "Tap Steam, then Steam starts")
        tap("Steam", row: true); shot("g03-2")
        tap("Steam starts"); shot("g03-3")
        tap("FalloutNV.exe"); shot("g03-4"); pause(1)
        fresh(game, "Game Page")
        step(3, "Tap Advanced, then Launch")
        tap("Advanced"); shot("g03-5")
        tap("Launch"); shot("g03-6"); pause(1)
        fresh(game, "Game Page", "Advanced")
        step(4, "Tap This game’s config")
        tap("This game's config"); shot("g03-7"); pause(1.5)
    }

    func testGuide04() {
        fresh("Settings")
        step(1, "Settings, top to bottom")
        pause(1); scroll(7); shot("g04-end")
    }

    func testGuide05() {
        fresh(game, "Game Page")
        step(1, "The game page, top to bottom")
        pause(1); scroll(4); shot("g05-end")
    }

    func testGuide06() {
        fresh("Settings")
        step(1, "Tap Settings, then Runtimes")
        tap("Runtimes"); shot("g06-1")
        step(2, "Tap Download and install")
        pause(1); tap("Download and install", under: "Visual C++ 2015-2022", then: 2); shot("g06-2")
        for _ in 0..<12 { if find("Install again", under: "Visual C++ 2015-2022") != nil { break }; pause(5) }
        shot("g06-3"); pause(1.5)
        fresh("Settings", "Runtimes")
        step(4, "Wine Mono, XAudio2 and Gecko")
        pause(1); scroll(5); shot("g06-4")
    }

    func testGuide07() {
        fresh(game, "Game Page")
        step(2, "Game page › Get Help")
        tap("Get Help", row: true, then: 3); shot("g07-1")           // Send Report is not tapped: it would send one
        tap("See What's Sent", then: 3); shot("g07-2"); pause(1)
    }

    func testGuide09() {
        fresh("Library")
        step(1, "Tap Settings: JIT is at the top")
        tap("Settings", row: true, then: 2.5); shot("g09-1"); pause(1.5)
        fresh("Settings", "JIT")
        step(3, "Settings › JIT › JIT method")
        tap("JIT method", then: 2); shot("g09-2"); pause(1)
        fresh("Settings", "JIT")
        step(4, "Tap Help with JIT")
        tap("Help with JIT", then: 2); shot("g09-3"); scroll(2); shot("g09-4")
    }

    func testGuide08() {
        fresh("Settings")
        step(1, "Settings › Advanced › Extended logging")
        tap("Advanced"); shot("g08-1")
        tap("Extended logging"); shot("g08-2"); pause(1)
        fresh(game, "Game Page")
        step(2, "Advanced › Live logs")
        tap("Advanced"); tap("Live logs"); shot("g08-3"); pause(1)
        fresh(game, "Game Page", "Advanced")
        step(3, "Turn on Crash debug")
        tap("Crash debug"); shot("g08-4"); pause(1)
        fresh("Settings")
        step(4, "Settings › Logs › Share Logs")
        tap("Logs", exact: true, row: true); shot("g08-5"); pause(1)
        tap("Share Logs", then: 6); shot("g08-6"); pause(1)
    }

    /// Guide 8's third step by itself: on the iPad the first tap on this switch did nothing, so other touches are tried until it is on.
    func testGuide08c() {
        func on() -> Bool { (app.switches.matching(NSPredicate(format: "label BEGINSWITH 'Crash debug'")).firstMatch.value as? String) == "1" }
        for (i, how) in ["tap", "hold", "slide", "row"].enumerated() {
            fresh(game, "Game Page", "Advanced"); pause(2)
            step(3 + i * 10, "Turn on Crash debug: \(how)")
            guard let e = find("Crash debug", row: true) else { log("MISSING Crash debug"); continue }
            let f = target(e), o = app.coordinate(withNormalizedOffset: .zero)
            let c = o.withOffset(CGVector(dx: f.midX, dy: f.midY)); pause(0.9)
            log("TAP \(f.minX) \(f.minY) \(f.width) \(f.height) 0.0 Crash debug")
            switch how {
            case "tap": c.tap()
            case "hold": c.press(forDuration: 0.15)
            case "slide": o.withOffset(CGVector(dx: f.minX + 16, dy: f.midY)).press(forDuration: 0.1, thenDragTo: o.withOffset(CGVector(dx: f.maxX - 8, dy: f.midY)))
            default: app.switches.matching(NSPredicate(format: "label BEGINSWITH 'Crash debug'")).firstMatch.switches.firstMatch.tap()
            }
            log("TAPPED Crash debug"); pause(8); let done = on(); log("SWITCH \(how) \(done)"); shot("g08c-\(i)"); pause(1)
            if done { break }
        }
    }

    /// Nothing can start here (the engine is left out): this shows what the starting screen does by itself.
    func testGuide10() {
        fresh("Library")
        step(1, "Tap Play: the starting screen")
        tap("Play", exact: true, row: true, then: 1.5)
        for i in 1...6 { shot("g10-\(i)"); pause(2) }
    }

    func testGuide11() {
        fresh("Settings")
        step(1, "Settings › Stores: pick one to sign in")
        tap("Epic Games"); shot("g11-1"); pause(1)
        fresh("Library", "Add a Game")
        step(3, "Get Battle.net, at the top")
        tap("Get Battle.net", then: 8); shot("g11-2"); pause(6); shot("g11-3b"); pause(1)
        fresh("Library")
        step(4, "Library: tap +, Add a Game, pick its .exe")
        tap("Add a Game", row: true, then: 3); shot("g11-3")
        for name in ["Games", "Celeste", "Celeste.exe"] where find(name, row: true) != nil { tap(name, row: true, then: 2) }
        pause(2); shot("g11-4"); pause(1)
        fresh("Library", "Add a Game")
        step(2, "Import a Folder or ZIP › Choose a Folder or ZIP")
        tap("Import a Folder or ZIP", then: 2); shot("g11-5")
        tap("Choose a Folder or ZIP", then: 5); shot("g11-6")
        for name in ["Browse", "On My iPhone", "On My iPad", "Downloads"] where find(name) != nil { tap(name, then: 3); shot("g11-\(name)") }
        if find("My Game") != nil { tap("My Game", then: 3); shot("g11-7"); tap("Open", exact: true, row: true, then: 6); shot("g11-8") }
        pause(2)
    }

    func testGuide12() {
        fresh(game, "Game Page")
        step(2, "Game page › Controls")
        tap("Controls"); shot("g12-1"); if find("Game's own") != nil { tap("Game's own", then: 4) } else if let n = find("Controller") { tap(at: CGPoint(x: screen.width * 0.85, y: n.frame.midY), "Controller", then: 4) }; shot("g12-2"); pause(1)
        fresh("Settings")
        step(4, "Settings › Pointer and touch")
        tap("Pointer and touch"); shot("g12-3"); scroll(2); shot("g12-4")
    }

    func testGuide13() {
        fresh("Settings")
        step(1, "Settings › Storage")
        tap("Storage", exact: true, row: true); shot("g13-1"); scroll(2)
        fresh("Settings")
        step(2, "External drives › Add drive or folder")
        tap("External drives"); shot("g13-2")
        tap("Add drive or folder", then: 5); shot("g13-3")
        if find("Browse") != nil { tap("Browse", then: 4) }; shot("g13-3b"); pause(1)
        fresh(game, "Game Page", "Steam")
        step(4, "Steam page › Install Location")
        pause(1); _ = reveal("Install Location"); shot("g13-4"); pause(1.5)
    }

    func testGuide14() {
        fresh("Settings")
        step(1, "Settings, at the bottom: Version and Updates")
        pause(1); _ = reveal("Version", tries: 12); scroll(2); shot("g14-1"); pause(1)
    }

    func testGuide15() {
        fresh(game, "Game Page")
        step(1, "Advanced › Reset to Recommended")
        tap("Advanced"); tap("Reset to Recommended"); shot("g15-1"); pause(1)
        fresh("Settings")
        step(2, "Advanced › Reset All Games to Recommended")
        tap("Advanced"); tap("Reset All Games"); shot("g15-2"); pause(1)
        fresh("Settings", "Advanced")
        step(3, "Tap Verify All Game Files")
        tap("Verify All Game Files"); shot("g15-3"); pause(1)
    }

    /// Memory+ stands at the top of Settings.
    func testGuide17() {
        fresh("Library")
        step(1, "Settings: Memory+ is at the top")
        tap("Settings", row: true, then: 2.5); shot("g17-1"); pause(1.5)
    }

    /// The first recording after the simulator starts runs behind: this one is thrown away (iPad runs start with it).
    func testWarmup() {
        fresh("Settings"); step(1, "Warm up"); scroll(2); fresh("Library")
    }

    func testGuide16() {
        fresh("Settings")
        step(3, "Settings › JIT")
        tap("JIT", exact: true, row: true); shot("g16-1"); scroll(3); shot("g16-2")
    }

    // MARK: The app's own screens with example data (GUIDE_DEMO). Nothing is sent and no game runs.

    func testGuide02demo() {
        fresh("Settings", "Steam and Dock", demo: "steam-code")
        step(3, "Steam Guard: type the code")
        tap("Sign in to Steam", then: 3); shot("g02d-1"); pause(6); shot("g02d-2")
        fresh("Settings", demo: "signed-in")
        step(4, "Signed in: Madeira Dock")
        tap("Steam and Dock", then: 3); shot("g02d-3")
        tap("Madeira Dock", row: true, then: 3); shot("g02d-4"); pause(1)
    }

    func testGuide07demo() {
        fresh(demo: "stopped")
        step(1, "The game stopped: tap Get Help")
        wait("Get Help"); shot("g07d-1"); tap("Get Help", exact: true, row: true, then: 3); shot("g07d-2")
        step(2, "Send Report (blocked in the example copy)")
        pause(1); tap("Send Report", then: 4); shot("g07d-3"); wait("What happened", 60); pause(3)
        step(3, "Read the answer and apply")
        shot("g07d-4"); drag(up: true); shot("g07d-5")
        for i in 6...9 {
            if find("Apply to") != nil { tap("Apply to", row: true, then: 4); shot("g07d-\(i)"); break }
            if !tap("Next", exact: true, row: true, then: 3) { break }
            shot("g07d-\(i)")
        }
        pause(2)
    }

    func testGuide09demo() {
        fresh("Library", demo: "jit-off")
        step(1, "Settings: tap Enable JIT")
        tap("Settings", row: true, then: 2.5); shot("g09d-0")
        tap("Enable JIT", then: 4); shot("g09d-0b"); pause(26); shot("g09d-0c"); pause(2)
        fresh("Library", demo: "jit-play")
        step(4, "Play turns JIT on by itself")
        tap("Play", exact: true, row: true, then: 6); shot("g09d-1"); pause(20); shot("g09d-2"); pause(8); shot("g09d-3")
    }

    func testGuide10demo() {
        for (n, demo, marks) in [(1, "start-normal", ["Loading Steam", "Signing in", "Signed in", "The game is starting"]),
                                 (2, "start-offline", ["No connection", "Offline", "The game is starting"]),
                                 (3, "start-busy", ["Steam says", "The game is starting"]),
                                 (4, "start-memory", ["Not enough memory"])] {
            fresh(demo: demo)
            step(n, demo)
            for m in marks { wait(m, 60); pause(3); shot("g10d-\(n)-\(m)") }
            pause(3)
        }
    }

    func testGuide12demo() {
        fresh(demo: "session")
        step(3, "The round button opens the menu")
        pause(6); shot("g12d-1")
        tap(at: CGPoint(x: app.frame.width * 0.92, y: app.frame.height * 0.12), "Game menu", then: 4)
        shot("g12d-2"); if find("Show touch buttons") != nil { tap("Show touch buttons", then: 3) }; shot("g12d-3"); if find("Done") != nil { tap("Done", then: 4) }; shot("g12d-4"); pause(2)
    }

    func testGuide13demo() {
        fresh("Settings", demo: "drive")
        step(3, "Find games on the drive")
        tap("External drives", then: 3); shot("g13d-1")
        tap("Find games", then: 5); shot("g13d-2")
        for g in ["Celeste", "Terraria"] where find(g) != nil { tap(g, then: 2) }
        shot("g13d-3"); if find("Add", row: true) != nil { tap("Add", row: true, then: 4) }; shot("g13d-4"); pause(1)
    }

    func testGuide15demo() {
        fresh("Settings", demo: "verify")
        step(4, "Verify All runs")
        tap("Advanced", then: 3); shot("g15d-1"); pause(28); shot("g15d-2"); pause(28); shot("g15d-3")
    }
}
