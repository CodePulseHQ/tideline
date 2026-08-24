import Foundation
import Testing

@testable import Tideline

@Suite("CrossingCache")
struct CrossingCacheTests {
    private func window(
        _ id: String, fetchedAt: Date = Date()
    ) -> CrossingCache.Window {
        CrossingCache.Window(
            crossingID: id,
            opensAt: fetchedAt.addingTimeInterval(600),
            closesAt: fetchedAt.addingTimeInterval(5400),
            fetchedAt: fetchedAt
        )
    }

    @Test("stores and returns a window")
    func storeAndRead() {
        let cache = CrossingCache()
        cache.store(window("st-michaels-mount"))
        #expect(cache.window(for: "st-michaels-mount") != nil)
    }

    @Test("misses return nil")
    func miss() {
        #expect(CrossingCache().window(for: "nowhere") == nil)
    }

    @Test("evicts an hour-old window")
    func evictsStale() {
        let cache = CrossingCache()
        cache.store(window("holy-island", fetchedAt: Date(timeIntervalSinceNow: -7200)))
        cache.evictStale()
        #expect(cache.window(for: "holy-island") == nil)
    }

    @Test("keeps a fresh window")
    func keepsFresh() {
        let cache = CrossingCache()
        cache.store(window("holy-island"))
        cache.evictStale()
        #expect(cache.window(for: "holy-island") != nil)
    }
}
