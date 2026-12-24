import XCTest

/// One test per guide. Each step() starts a new clip.
final class Guides: GuideCase {
    override func tearDown() { log("END"); super.tearDown() }

    func testGuide03() {
        quietStart()
        step(1, "Touch and hold the game, then tap Game Page")
        pause(1)
        tap("Fallout: New Vegas", hold: 1.2)
        tap("Game Page")
        shot("g03-1")
        step(2, "Tap Steam, then Steam starts")
        tap("Steam")
        shot("g03-2")
        tap("Steam starts")
        shot("g03-3")
        back()
        step(3, "Tap Advanced, then Launch")
        tap("Advanced")
        tap("Launch")
        shot("g03-4")
        back()
        step(4, "Tap This game's config")
        tap("This game's config")
        shot("g03-5")
        pause(1.5)
    }
}
