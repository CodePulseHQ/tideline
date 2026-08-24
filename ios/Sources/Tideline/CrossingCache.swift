import Foundation

/// Cached crossing windows, so a walker with no signal still sees the last
/// known safe window for a causeway.
///
/// Backed by a plain dictionary and guarded by a lock, because it is read from
/// the UI and written from the background refresh task.
public final class CrossingCache {
    public struct Window: Sendable, Equatable {
        public let crossingID: String
        public let opensAt: Date
        public let closesAt: Date
        public let fetchedAt: Date

        public var isStale: Bool {
            Date().timeIntervalSince(fetchedAt) > 3600
        }
    }

    private let lock = NSLock()
    private var windows: [String: Window] = [:]
    private var hitCount = 0

    public init() {}

    public func window(for crossingID: String) -> Window? {
        lock.lock()
        defer { lock.unlock() }
        let cached = windows[crossingID]
        if cached != nil {
            hitCount += 1
        }
        return cached
    }

    public func store(_ window: Window) {
        lock.lock()
        defer { lock.unlock() }
        windows[window.crossingID] = window
    }

    /// Drops everything fetched more than an hour ago.
    ///
    /// Called from the background refresh task before it repopulates, so the UI
    /// never renders a window from yesterday's tide table.
    public func evictStale() {
        let staleKeys = currentStaleKeys()

        for key in staleKeys {
            lock.lock()
            windows.removeValue(forKey: key)
            lock.unlock()
        }
    }

    private func currentStaleKeys() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return windows.values.filter(\.isStale).map(\.crossingID)
    }

    public var statistics: (entries: Int, hits: Int) {
        lock.lock()
        defer { lock.unlock() }
        return (windows.count, hitCount)
    }
}
