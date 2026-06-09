// package net.redeemx.patron.wtlc

// import android.provider.Settings
// import io.flutter.embedding.android.FlutterActivity
// import io.flutter.embedding.engine.FlutterEngine
// import io.flutter.plugin.common.MethodChannel

// // import org.altbeacon.beacon.BeaconManager

// class MainActivity : FlutterActivity() {
//     private val CHANNEL = "custom/device_id"

//     override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//         super.configureFlutterEngine(flutterEngine)

//         // Disable AltBeacon distance model update to prevent network fetch
//         // BeaconManager.setDistanceModelUpdateUrl("")

//         MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
//                 call,
//                 result ->
//             if (call.method == "getDeviceId") {
//                 val androidId =
//                         Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
//                 result.success(androidId)
//             } else {
//                 result.notImplemented()
//             }
//         }
//     }
// }


package net.redeemx.patron.wtlc

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat


class MainActivity : FlutterActivity() {
    private val CHANNEL = "custom/device_id"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Flutter channel for device ID
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getDeviceId") {
                val androidId = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
                result.success(androidId)
            } else {
                result.notImplemented()
            }
        }

        // Store deferred link at cold start
        handleDeepLink(intent)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android 12+ SplashScreen API: must run before super.onCreate so VIEW/deeplink
        // cold starts get the same splash treatment as MAIN/LAUNCHER.
        installSplashScreen()
        super.onCreate(savedInstanceState)
        // Cold start fallback
        handleDeepLink(intent)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleDeepLink(intent)
    }

   private fun handleDeepLink(intent: Intent?) {
        val data: Uri? = intent?.data
        if (data != null) {
            val deepLink = data.toString()
            Log.d("MainActivity", "Deferred Link stored: $deepLink")
          val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            prefs.edit().putString("flutter.deferred_link", deepLink).apply()
        }
    }
}