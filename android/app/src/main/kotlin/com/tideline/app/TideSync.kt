package com.tideline.app

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull

/**
 * Keeps the local crossing cache warm.
 *
 * One long-lived poller per watched causeway, plus a shutdown path used when the
 * user signs out or the app is being torn down.
 */
class TideSync(
    private val api: TidelineApi,
    private val cache: CrossingCache,
    private val pollInterval: Long = 15 * 60 * 1000L,
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val pollers = mutableMapOf<String, Job>()

    fun watch(crossingId: String) {
        if (pollers.containsKey(crossingId)) return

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

    /**
     * Stops every poller and waits for them to finish, so nothing writes to the
     * cache after teardown.
     *
     * Gives up after [timeoutMillis] rather than blocking sign-out for ever.
     */
    suspend fun shutdown(timeoutMillis: Long = 5_000L) {
        val running = pollers.values.toList()
        running.forEach { it.cancel() }

        withTimeoutOrNull(timeoutMillis) {
            for (job in running) {
                job.join()
            }
        }

        pollers.clear()
    }

    val watchedCount: Int
        get() = pollers.size
}
