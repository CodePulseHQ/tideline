package com.tideline.app

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * Keeps the local crossing cache warm.
 *
 * One long-lived poller per watched causeway.
 */
class TideSync(
    private val api: TidelineApi,
    private val cache: CrossingCache,
    private val pollInterval: Long = 15 * 60 * 1000L,
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val pollers = mutableMapOf<String, Job>()

    fun watch(crossingId: String) {
        pollers[crossingId] = scope.launch {
            while (true) {
                runCatching { api.fetchWindow(crossingId) }
                    .onSuccess { cache.store(it) }
                delay(pollInterval)
            }
        }
    }

    fun unwatch(crossingId: String) {
        pollers.remove(crossingId)?.cancel()
    }

    val watchedCount: Int
        get() = pollers.size
}
