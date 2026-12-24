import XCTest

/// Opens the main screens, with a picture and the list of labels of each: a map for writing the guides' taps.
final class Crawl: GuideCase {
    func testCrawl() {
        shot("00-first-open")
        for t in ["Library", "Store", "Downloads", "Settings"] {
            fresh(t); shot("tab-\(t)")
        }
        fresh("Fallout: New Vegas"); shot("hold-menu")
        for r in ["Get Help", "Fixes", "Display", "Controls", "Steam", "Advanced"] {
            fresh("Fallout: New Vegas", "Game Page", r); shot("game-\(r)")
        }
    }
}
