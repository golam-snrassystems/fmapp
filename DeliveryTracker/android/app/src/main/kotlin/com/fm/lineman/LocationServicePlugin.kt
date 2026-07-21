package com.fm.lineman


import com.fm.lineman.locationshare.LocationStreamHandler
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.Build
import android.os.IBinder
import android.util.Log
import com.fm.lineman.locationshare.LocationSenderConstants
import com.fm.lineman.locationshare.LocationSenderService
import com.fm.lineman.locationshare.LocationUpdateListener
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler


class LocationServicePlugin : FlutterPlugin, ActivityAware, MethodCallHandler, LocationUpdateListener {
    private var locationStreamEventHandler: LocationStreamHandler? = null
    private var channel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var context: Context? = null
    private var pendingResult: MethodChannel.Result? = null
    private var locationService: LocationSenderService? = null
    private var bound = false

    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, service: IBinder?) {
            val binder = service as LocationSenderService.LocationBinder
            locationService = binder.getService()
            locationService?.setLocationUpdateListener(this@LocationServicePlugin)
            bound = true
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            locationService?.setLocationUpdateListener(null)
            locationService = null
            bound = false
        }
    }

    companion object {
        private const val METHOD_CHANNEL_TAG = "com.fm.lineman/location"
        private const val EVENT_CHANNEL_TAG = "com.fm.lineman/location_events"
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, METHOD_CHANNEL_TAG)
        channel?.setMethodCallHandler(this)
        locationStreamEventHandler = LocationStreamHandler()
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, EVENT_CHANNEL_TAG).apply {
            setStreamHandler(locationStreamEventHandler)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        pendingResult = result
        when (call.method) {
            LocationSenderConstants.START_SENDING -> {
                val interval =
                    call.argument<Int>(LocationSenderConstants.INTERVAL)?.toLong() ?: 5000L
                val tripOTP =
                    call.argument<String>(LocationSenderConstants.TRIP_OTP_ARG)
                startLocationService(interval, tripOTP)
                result.success(true)
            }

            LocationSenderConstants.STOP_SENDING -> {
                stopLocationService()
                result.success(true)
            }

            LocationSenderConstants.IS_SERVICE_RUNNING -> {
                result.success(LocationSenderService.isRunning)
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    private fun startLocationService(interval: Long, tripOTP: String? = null) {
        context?.let { ctx ->
            val intent = Intent(ctx, LocationSenderService::class.java).apply {
                putExtra(LocationSenderConstants.INTERVAL, interval)
                putExtra(LocationSenderConstants.TRIP_OTP_ARG, tripOTP)
                action = LocationSenderConstants.START_SENDING
            }
            // Bind to the service
            ctx.bindService(intent, serviceConnection, Context.BIND_AUTO_CREATE)

            // Start the service as foreground
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                ctx.startForegroundService(intent)
            } else {
                ctx.startService(intent)
            }


        }
    }

    private fun stopLocationService() {
        context?.let { ctx ->
            // Unbind from service
            if (bound) {
                ctx.unbindService(serviceConnection)
                bound = false
            }
            // Stop the service
            val intent = Intent(ctx, LocationSenderService::class.java).apply {
                action = LocationSenderConstants.STOP_SENDING
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                ctx.startForegroundService(intent)
            } else {
                ctx.startService(intent)
            }
            Log.d("LINEMAN_LOCATION", "stopLocationService: stopService called")
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)

        // Ensure we unbind from the service
        if (bound) {
            context?.unbindService(serviceConnection)
            bound = false
        }

        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        context = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {}
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        context = binding.activity
    }

    override fun onDetachedFromActivity() {
        context?.let {
            //closeOverlayService(it)
        }
        //stopLocationSending()
    }

    override fun onLocationUpdate(location: android.location.Location) {
        locationStreamEventHandler?.sendLocationUpdate(
            mapOf(
                "event" to "location",
                "data" to mapOf(
                    "latitude" to location.latitude,
                    "longitude" to location.longitude,
                    "accuracy" to location.accuracy,
                    "timestamp" to location.time,
                    "speed" to location.speed,
                    "bearing" to location.bearing,
                    "altitude" to location.altitude,
                    "provider" to (location.provider ?: "unknown")
                )
            )
        )
    }

    override fun onError(error: String) {
        locationStreamEventHandler?.sendError(
            "LOCATION_ERROR", error, mapOf(
                "event" to "location_error",
                "data" to mapOf(
                    "message" to error
                )
            )
        )
    }
}
