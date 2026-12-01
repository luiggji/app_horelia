package br.com.horelia.cliente

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // "Abrir ajustes" of the notification preferences (spec 006, research
        // R11): the notification settings of Horélia, with no package for it.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SETTINGS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != OPEN_NOTIFICATION_SETTINGS) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                try {
                    startActivity(notificationSettings())
                    result.success(null)
                } catch (error: Exception) {
                    result.error("unavailable", "The settings could not open.", null)
                }
            }
    }

    private fun notificationSettings(): Intent =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
        }

    private companion object {
        const val SETTINGS_CHANNEL = "br.com.horelia/settings"
        const val OPEN_NOTIFICATION_SETTINGS = "openNotificationSettings"
    }
}
