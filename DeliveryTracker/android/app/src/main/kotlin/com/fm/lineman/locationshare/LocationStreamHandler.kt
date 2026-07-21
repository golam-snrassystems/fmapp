package com.fm.lineman.locationshare

import android.util.Log
import io.flutter.plugin.common.EventChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancelChildren
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class LocationStreamHandler : EventChannel.StreamHandler, CoroutineScope {
    private var eventSink: EventChannel.EventSink? = null
    private var locationSettings = mutableMapOf<String, Any>()

    // Create a coroutine scope tied to the main thread
    override val coroutineContext = SupervisorJob() + Dispatchers.Main

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        // Cancel all running coroutines when stream is cancelled
        coroutineContext.cancelChildren()
    }

    fun sendLocationUpdate(locationData: Map<String, Any>) {
        launch {
            eventSink?.success(locationData)
            Log.d("LINEMAN_LOCATION", "sendLocationUpdate: ${locationData}")
        }
    }

    fun updateSettings(settings: Map<String, Any>) {
        launch {
            locationSettings.putAll(settings)
            // Apply settings to location service
            // This can now be a suspend function if needed
            applyLocationSettings(settings)
        }
    }

    fun sendError(errorCode: String, errorMessage: String, details: Map<String, Any?>? = null) {
        launch {
            eventSink?.error(errorCode, errorMessage, details)
        }
    }

    // Example of using suspend functions for async operations
    private suspend fun applyLocationSettings(settings: Map<String, Any>) {
        withContext(Dispatchers.IO) {
            // Perform any heavy operations on IO thread
            // e.g., database updates, network calls, etc.

            // Example: Simulated async operation
            delay(100) // This would be your actual async work

            // Switch back to Main thread for UI updates if needed
            withContext(Dispatchers.Main) {
                // Update UI or send confirmation back to Flutter
                eventSink?.success(mapOf("settingsApplied" to true))
            }
        }
    }

    // Batch location updates if needed
    fun sendBatchLocationUpdate(locations: List<Map<String, Any>>) {
        launch {
            // Process locations in batches to avoid overwhelming the Flutter side
            locations.chunked(10).forEach { batch ->
                eventSink?.success(mapOf(
                    "type" to "batch",
                    "locations" to batch
                ))
                delay(100) // Small delay between batches
            }
        }
    }

    // Clean up resources
    fun dispose() {
        coroutineContext.cancelChildren()
    }
}