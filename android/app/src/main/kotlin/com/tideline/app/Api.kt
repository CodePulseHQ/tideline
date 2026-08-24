package com.tideline.app

import java.time.Instant
import java.util.concurrent.ConcurrentHashMap

/** One safe-crossing window for a causeway. */
data class CrossingWindow(
    val crossingId: String,
    val opensAt: Instant,
    val closesAt: Instant,
    val fetchedAt: Instant = Instant.now(),
)

interface TidelineApi {
    suspend fun fetchWindow(crossingId: String): CrossingWindow
}

/**
 * Local cache of the last known window per causeway.
 *
 * Thread-safe by construction: a walker on a cliff path is reading this from
 * the UI thread while the poller writes to it from IO.
 */
class CrossingCache {
    private val windows = ConcurrentHashMap<String, CrossingWindow>()

    fun store(window: CrossingWindow) {
        windows[window.crossingId] = window
    }

    fun window(crossingId: String): CrossingWindow? = windows[crossingId]

    fun evictOlderThan(cutoff: Instant) {
        windows.entries.removeIf { it.value.fetchedAt.isBefore(cutoff) }
    }

    val size: Int get() = windows.size
}
