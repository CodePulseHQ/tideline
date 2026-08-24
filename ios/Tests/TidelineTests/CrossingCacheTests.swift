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
}
