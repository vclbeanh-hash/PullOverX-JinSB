import XCTest
@testable import PullOverXUI

final class StoreTests: XCTestCase {
    func testBoundsAndDuplicates() {
        var o = Options()
        o.slots = 0
        o.recentCount = 1000
        o.hidden = 99
        o.size = 5
        o.favorites = ["a", "", "a", "b"]
        o.normalize()
        XCTAssertEqual(o.slots, 1)
        XCTAssertEqual(o.recentCount, 99)
        XCTAssertEqual(o.hidden, 80)
        XCTAssertEqual(o.size, 34)
        XCTAssertEqual(o.favorites, ["a", "b"])
    }

    func testCatalogPersistenceAndCallbacks() async {
        await MainActor.run {
            let suite = "vn.pox.test." + UUID().uuidString
            let defaults = UserDefaults(suiteName: suite)!
            defer { defaults.removePersistentDomain(forName: suite) }
            let a = POXApp(id: "a", name: "A")
            let b = POXApp(id: "b", name: "B")
            var selected: [String] = []
            var snapshot: NSDictionary?
            let s = Store(apps: [a, b, a], recents: ["b", "unknown", "b", "a"],
                          defaults: defaults, onSelect: { selected.append($0) }, onChange: { snapshot = $0 })
            XCTAssertEqual(s.visible.map(\.id), ["b", "a"])
            s.options.recentCount = 1
            XCTAssertEqual(s.visible.map(\.id), ["b"])
            s.toggle(a)
            s.toggle(b)
            s.options.favoritesMode = true
            XCTAssertEqual(s.visible.map(\.id), ["a", "b"])
            s.toggle(a)
            XCTAssertEqual(snapshot?["favorites"] as? [String], ["b"])
            s.options.haptics = false
            s.choose(b)
            s.options.enabled = false
            s.choose(a)
            XCTAssertEqual(selected, ["b"])
            let reopened = Store(apps: [a, b], recents: [], defaults: defaults, onSelect: nil, onChange: nil)
            XCTAssertEqual(reopened.visible.map(\.id), ["b"])
            XCTAssertFalse(reopened.options.enabled)
            reopened.options = Options()
            XCTAssertTrue(reopened.favorites.isEmpty)
            XCTAssertEqual(reopened.options.slots, 8)
        }
    }
}
