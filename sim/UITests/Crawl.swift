import XCTest

/// Opens the main screens and every Settings and game page row, with a picture and the list of labels of each.
final class Crawl: GuideCase {
    func testCrawl() {
        shot("00-first-open")
        quietStart()
        shot("01-library")
        for t in ["Store", "Downloads", "Search", "Settings"] {
            if let e = find(t, exact: true) { e.tap(); pause(1.5); shot("tab-\(t)") } else { log("NOTAB \(t)") }
        }
        for r in ["Display and Graphics", "Memory and sync", "Pointer and touch", "Controllers", "Runtimes", "Storage", "Saves and backups",
                  "External drives", "JIT", "Steam and Dock", "Appearance", "Logs", "Advanced", "Version"] {
            if let e = reveal(r, tries: 10) { e.tap(); pause(1.5); shot("set-\(r)"); back() } else { log("NOROW \(r)") }
            for _ in 0..<5 { drag(up: false, by: 0.5) }
        }
        if let e = find("Library", exact: true) { e.tap(); pause(1.5) }
        guard let g = find("Hollow Knight") else { log("NOGAME"); return }
        g.press(forDuration: 1.3); pause(1.5); shot("hold-menu")
        find("Game Page")?.tap(); pause(2); shot("game-page")
        for r in ["Fixes", "Display", "Controls", "Steam", "Get Help", "Advanced"] {
            if let e = reveal(r, tries: 6) { e.tap(); pause(1.5); shot("game-\(r)"); back() } else { log("NOROW game \(r)") }
            for _ in 0..<3 { drag(up: false, by: 0.5) }
        }
    }
}
