package com.fm.lineman.locationshare

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ComponentCallbacks2
import android.content.Context
import android.content.Intent
import android.os.Binder
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.os.SystemClock
import android.util.Log
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.fishmongers.delivery_tracker.R
import com.google.android.gms.location.LocationServices
import okhttp3.Call
import okhttp3.Callback
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import org.json.JSONObject
import java.io.IOException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

interface LocationUpdateListener {
    fun onLocationUpdate(location: android.location.Location)
    fun onError(error: String)
}

class LocationSenderService : Service() {
    private var notification: NotificationCompat.Builder? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private val coroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val binder = LocationBinder()
    private var locationClient: LocationClient? = null
    private var locationJob: Job? = null
    private var wakeLockJob: Job? = null
    private var locationUpdateListener: LocationUpdateListener? = null
    private var tripOtp: String? = null
    private val client = OkHttpClient()
    private val apiUrl = "https://staging-retail.fishmongers.biz/api/v1"

    private fun setTripOtp(otp: String) {
        tripOtp = otp
    }

    fun setLocationUpdateListener(listener: LocationUpdateListener?) {
        locationUpdateListener = listener
    }

    companion object {
        const val CHANNEL_ID = "SENDER_CHANNEL_ID"
        const val WAKE_LOCK_TAG = "LocationSenderService::lock"
        const val NOTIFICATION_ID = 9674
        var isRunning: Boolean = false
        var lastIntent: Intent? = null
    }

    data class LocationUpdate(
        val latitude: Double = 0.0,
        val longitude: Double = 0.0,
        val timestamp: Long = 0,
        val accuracy: Float = 0f,
        val speed: Float = 0f,
        val bearing: Float = 0f
    )


    inner class LocationBinder : Binder() {
        fun getService(): LocationSenderService = this@LocationSenderService
    }

    override fun onBind(intent: Intent?): IBinder {
        return binder
    }

    override fun onCreate() {
        super.onCreate()
        locationClient = LocationClient(
            applicationContext,
            LocationServices.getFusedLocationProviderClient(applicationContext),
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel =
                NotificationChannelCompat.Builder(CHANNEL_ID, NotificationManager.IMPORTANCE_HIGH)
                    .apply {
                        setName("FM Lineman Location Sharing")
                        setDescription("FM Lineman Location Sharing Service")
                    }.build()

            NotificationManagerCompat.from(applicationContext).createNotificationChannel(channel)
        }
        notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Trip is Ongoing")
            .setContentText("We're sharing your current location to our servers, for monitoring current trips.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setOngoing(true)
            .setAutoCancel(false)
        notification?.let {
            startForeground(NOTIFICATION_ID, notification!!.build())
        }
    }


    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        startWakeLock()
        lastIntent = intent  // Store the intent
        val tripOTP = lastIntent?.getStringExtra(LocationSenderConstants.TRIP_OTP_ARG)
        val interval = lastIntent?.getLongExtra(LocationSenderConstants.INTERVAL, 20000L)
        val intentAction = lastIntent?.action ?: LocationSenderConstants.START_SENDING
        Log.d(
            "TESTING",
            "LocationSender onStartCommand: CALLED tripOTP $tripOTP interval $interval action $intentAction flags $flags startId $startId"
        )
        if (tripOTP != null) {
            setTripOtp(tripOTP)
        };
        when (intentAction) {
            LocationSenderConstants.START_SENDING -> {
                isRunning = true
                startSending(interval)
            }

            LocationSenderConstants.STOP_SENDING -> {
                isRunning = false
                stopSending()
            }
        }

        return START_STICKY
    }


    private fun stopSending() {
        Log.d(LocationSenderService::class.java.simpleName, "stopSending: Called")
        try {
            locationJob?.cancel()
            locationJob = null
            stopWakeLock()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
                NotificationManagerCompat.from(applicationContext).cancel(NOTIFICATION_ID)
            } else {
                stopForeground(/* removeNotification = */ true)
            }
            stopSelf()
        } catch (ex: Exception) {
            Log.d(
                LocationSenderService::class.java.simpleName,
                "Service stopped without being started: ${ex.message}"
            )
        }
    }

    private fun stopWakeLock() {
        try {
            wakeLockJob?.let {
                try {
                    if (it.isActive) {
                        wakeLockJob?.cancel()
                    } else {
                    }
                } catch (ex: Exception) {
                    Log.i("TESTING", "LOCATION_SERVICE wakelock stop failed ${ex.message}")
                }
            }
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
            wakeLock = null
        } catch (ex: Exception) {
            Log.i("TESTING", "LOCATION_SERVICE wakelock stop failed ${ex.message}")
        }
    }

    override fun onDestroy() {
        /*coroutineScope.cancel()
        locationClient = null*/
        Log.d("TESTING", "${LocationSenderService::class.simpleName} onDestroy: Service Stopped")

        super.onDestroy()
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        Log.d("TESTING", "onTrimMemory: LOCATION_SERVICE level $level")

        // TRIM_MEMORY_RUNNING_CRITICAL or TRIM_MEMORY_COMPLETE indicate critical memory situations
        if (level >= ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL) {
            val restartServiceIntent =
                Intent(applicationContext, LocationSenderService::class.java).also {
                    it.setPackage(packageName)
                    // Use the stored lastIntent instead of the undefined intent
                    lastIntent?.extras?.let { extras ->
                        it.putExtras(extras)
                    }
                }

            val restartServicePendingIntent: PendingIntent = PendingIntent.getService(
                this, 1, restartServiceIntent,
                PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE
            )

            val alarmService: AlarmManager =
                applicationContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmService.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME,
                SystemClock.elapsedRealtime() + 1000,
                restartServicePendingIntent
            )
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        val restartServiceIntent =
            Intent(applicationContext, LocationSenderService::class.java).apply {
                setPackage(packageName)
                // Use lastIntent instead of rootIntent to preserve the original extras
                lastIntent?.extras?.let { extras ->
                    putExtras(extras)
                }
            }
        val restartServicePendingIntent: PendingIntent = PendingIntent.getService(
            this, 1, restartServiceIntent,
            PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE
        )
        val alarmService: AlarmManager =
            applicationContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmService.setAndAllowWhileIdle(
            AlarmManager.ELAPSED_REALTIME,
            SystemClock.elapsedRealtime() + 1000,
            restartServicePendingIntent
        )
    }

    private fun startSending(interval: Long?) {
        if (tripOtp == null) {
            locationUpdateListener?.onError("Trip OTP not set")
            return
        }

        // Cancel previous job if exists to prevent duplicates
        locationJob?.cancel()
        
        Log.d("TESTING", "startSending: Initializing new tracking flow for OTP $tripOtp with interval $interval")

        locationJob = locationClient?.getLocationUpdates(interval ?: 20000L)
            ?.catch { exception ->
                Log.d("TESTING", "LocationSendingException $exception")
                locationUpdateListener?.onError(exception.message ?: "Unknown error occurred")
            }?.onEach { location ->
                try {
                    Log.d("TESTING", "LOCATION SEND: ${location.latitude}, ${location.longitude}")

                    // Create location update object
                    val locationUpdate = LocationUpdate(
                        latitude = location.latitude,
                        longitude = location.longitude,
                        timestamp = location.time,
                        accuracy = location.accuracy,
                        speed = location.speed,
                        bearing = location.bearing
                    )
                    // Create JSON object for Laravel API
                    val json = JSONObject()
                    json.put("order_id", tripOtp)
                    json.put("latitude", location.latitude)
                    json.put("longitude", location.longitude)
                    json.put("accuracy", location.accuracy)
                    json.put("speed", location.speed)
                    json.put("bearing", location.bearing)
                    json.put("timestamp", location.time)

                    val body = json.toString().toRequestBody("application/json; charset=utf-8".toMediaType())
                    val request = Request.Builder()
                        .url("$apiUrl/delivery/update-location")
                        .post(body)
                        .build()

                    client.newCall(request).enqueue(object : Callback {
                        override fun onFailure(call: Call, e: IOException) {
                            Log.e("TESTING", "API_FAILURE: ${e.message}")
                            locationUpdateListener?.onError("Failed to update location: ${e.message}")
                        }

                        override fun onResponse(call: Call, response: Response) {
                            if (response.isSuccessful) {
                                Log.d("TESTING", "API_SUCCESS: Location updated for OTP $tripOtp")
                                locationUpdateListener?.onLocationUpdate(location)
                            } else {
                                Log.e("TESTING", "API_ERROR: ${response.code}")
                            }
                            response.close()
                        }
                    })

                } catch (ex: Exception) {
                    Log.e("TESTING", "LocationSendingException ${ex.message}")
                    locationUpdateListener?.onError(
                        ex.localizedMessage ?: ex.message ?: "Unknown error"
                    )
                }
            }?.launchIn(coroutineScope)
    }

    private fun startWakeLock() {
        if (wakeLock?.isHeld == true) return
        
        val pm = getSystemService(POWER_SERVICE) as PowerManager
        val interval = 120 * 60 * 1000L
        wakeLock = pm.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            WAKE_LOCK_TAG
        )
        wakeLockJob = CoroutineScope(Dispatchers.Default).launch {
            try {
                wakeLock?.acquire(interval)
                Log.d("TESTING", "WakeLock acquired for 120 minutes")
            } catch (e: Exception) {
                Log.e("TESTING", "Failed to acquire WakeLock: ${e.message}")
            }
        }
    }


}