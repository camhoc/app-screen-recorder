import XCTest

/// Opens the main screens and every Settings and game page row, with a picture and the list of labels of each.
final class Crawl: GuideCase {
    func testCrawl() {
        shot("00-first-open")
        quietStart()
        shot("01-library")
        for t in ["Store", "Downloads", "Search", "Settings"] {
            if let e = find(t, exact: true) { press(e); pause(1); shot("tab-\(t)") } else { log("NOTAB \(t)") }
        }
        for r in ["Display and Graphics", "Memory and sync", "Pointer and touch", "Controllers", "Runtimes", "Storage", "Saves and backups",
                  "External drives", "JIT", "Steam and Dock", "Appearance", "Logs", "Advanced", "Version"] {
            if let e = reveal(r, tries: 10) { press(e); pause(1); shot("set-\(r)"); back() } else { log("NOROW \(r)") }
            if let e = find("Settings", exact: true) { press(e); pause(0.6) }
        }
        if let e = find("Library", exact: true) { press(e); pause(1) }
        guard let g = find("Hollow Knight") else { log("NOGAME"); return }
        press(g, hold: 1.3); pause(1); shot("hold-menu")
        if let p = find("Game Page") { press(p) }; pause(2); shot("game-page")
        for r in ["Fixes", "Display", "Controls", "Steam", "Get Help", "Advanced"] {
            if let e = reveal(r, tries: 6) { press(e); pause(1); shot("game-\(r)"); back() } else { log("NOROW game \(r)") }
            for _ in 0..<2 { drag(up: false, by: 0.5) }
        }
    }
}
