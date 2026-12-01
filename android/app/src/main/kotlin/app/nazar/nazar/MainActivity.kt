package app.nazar.nazar

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * Hosts the Flutter app, the bank-SMS bridge ([SmsBridge]) and the
 * payment-app notification bridge ([NotificationBridge]).
 */
class MainActivity : FlutterActivity() {
    private var sms: SmsBridge? = null
    private var notifications: NotificationBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sms = SmsBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        notifications = NotificationBridge(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SmsBridge.PERMISSION_REQUEST) {
            sms?.onPermissionResult(
                grantResults.isNotEmpty() &&
                    grantResults.all { it == PackageManager.PERMISSION_GRANTED },
            )
        }
    }

    override fun onDestroy() {
        sms?.dispose()
        notifications?.dispose()
        super.onDestroy()
    }
}
