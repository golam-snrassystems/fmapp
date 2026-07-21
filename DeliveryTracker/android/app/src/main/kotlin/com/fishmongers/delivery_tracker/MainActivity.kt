package com.fishmongers.delivery_tracker

import android.app.KeyguardManager
import android.content.Context
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.fm.lineman.LocationServicePlugin

class MainActivity : FlutterActivity() {
    private val openKeyguard = "OPEN_KEYGUARD"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(LocationServicePlugin())
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val methodChannel = MethodChannel(messenger, RequiredChannel)

        methodChannel.setMethodCallHandler { call, result ->
            if (call.method == openKeyguard) {
                turnScreenOnAndKeyguardOff {
                    result.success(it)
                }
            }
        }
    }

    companion object {
        private const val RequiredChannel = "OPEN_KEYGUARD_CHANNEL"
    }

    private fun FlutterActivity.turnScreenOnAndKeyguardOff(result: ((String) -> Unit)? = null) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            window.addFlags(
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        or WindowManager.LayoutParams.FLAG_ALLOW_LOCK_WHILE_SCREEN_ON
            )
        }

        with(getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                requestDismissKeyguard(this@turnScreenOnAndKeyguardOff, object :
                    KeyguardManager.KeyguardDismissCallback() {
                    override fun onDismissError() {
                        super.onDismissError()
                        result?.invoke("ERROR")
                    }
                    override fun onDismissSucceeded() {
                        super.onDismissSucceeded()
                        result?.invoke("SUCCESS")
                    }
                    override fun onDismissCancelled() {
                        super.onDismissCancelled()
                        result?.invoke("CANCELLED")
                    }
                })
            }
        }
    }
}
