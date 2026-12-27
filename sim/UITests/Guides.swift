import XCTest

/// One test per guide. Each step() starts a new clip; fresh() ends the one before it.
final class Guides: GuideCase {
    override func tearDown() { log("END"); slow(false); super.tearDown() }

    private let game = "Fallout: New Vegas"

    /// Runs first: the setup shows until it is finished or skipped.
    func testGuide01() {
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
        step(3, "It says Installed"); shot("g06-3"); pause(1.5)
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
        if let e = reveal("Share Logs") { log("SEEN \(e.frame)") }
        scroll(2); shot("g08-6")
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
        fresh("Store")
        step(3, "Store › Other")
        tap("Other", row: true); shot("g11-2"); pause(1)
        fresh("Library")
        step(4, "Library: tap +, Add a Game, pick its .exe")
        tap("Add a Game", row: true, then: 3); shot("g11-3")
        for name in ["Games", "Celeste"] where find(name, row: true) != nil { tap(name, row: true, then: 2) }
        shot("g11-4"); pause(1)
        fresh("Library", "Add a Game")
        step(2, "Import a Folder or ZIP › Choose a Folder or ZIP")
        tap("Import a Folder or ZIP", then: 2); shot("g11-5")
        tap("Choose a Folder or ZIP", then: 5); shot("g11-6")
        for name in ["On My iPhone", "On My iPad", "Downloads"] where find(name) != nil { tap(name, then: 3); shot("g11-\(name)") }
        if find("My Game") != nil { tap("My Game", then: 3); shot("g11-7"); tap("Open", exact: true, row: true, then: 6); shot("g11-8") }
        pause(2)
    }

    func testGuide12() {
        fresh(game, "Game Page")
        step(2, "Game page › Controls")
        tap("Controls"); shot("g12-1"); scroll(2); shot("g12-2")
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
        tap("Add drive or folder", then: 5); shot("g13-3"); pause(1)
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
}
