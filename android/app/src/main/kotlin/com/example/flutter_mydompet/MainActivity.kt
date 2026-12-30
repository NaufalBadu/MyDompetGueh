package com.example.flutter_mydompet

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Menyimpan dan membuka file lewat pemilih file bawaan Android, tanpa izin penyimpanan. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var content: String = ""
    private var permission: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dompetkos/files")
            .setMethodCallHandler { call, result -> handle(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dompetkos/notifications")
            .setMethodCallHandler { call, result -> handleNotification(call, result) }
    }

    private fun handleNotification(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestPermission" -> requestNotificationPermission(result)
            "schedule" -> {
                val items = call.argument<List<Map<String, Any>>>("items") ?: emptyList()
                Notifications.replace(applicationContext, items)
                result.success(null)
            }
            "test" -> {
                Notifications.show(
                    applicationContext, 999, "DompetKos", "Notifikasi sudah aktif."
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun notificationsEnabled(): Boolean =
        (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
            .areNotificationsEnabled()

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        // Izin baru diminta lewat dialog mulai Android 13.
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            if (permission != null) {
                result.success(false)
                return
            }
            permission = result
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PERMISSION)
        } else {
            result.success(notificationsEnabled())
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION) return
        permission?.success(
            grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        )
        permission = null
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "save" && call.method != "open") {
            result.notImplemented()
            return
        }
        if (pending != null) {
            result.error("busy", "Pemilih file masih terbuka", null)
            return
        }

        val saving = call.method == "save"
        val intent = Intent(
            if (saving) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
        ).addCategory(Intent.CATEGORY_OPENABLE)

        if (saving) {
            content = call.argument<String>("content") ?: ""
            intent.type = call.argument<String>("mime") ?: "text/plain"
            intent.putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
        } else {
            // Sebagian pengelola file tidak mengenali jenis .json.
            intent.type = "*/*"
        }

        pending = result
        try {
            startActivityForResult(intent, if (saving) SAVE else OPEN)
        } catch (e: Exception) {
            pending = null
            result.error("unavailable", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE && requestCode != OPEN) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null

        val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
        try {
            if (requestCode == SAVE) {
                if (uri == null) {
                    result.success(false)
                } else {
                    val stream = contentResolver.openOutputStream(uri, "wt")
                        ?: throw IllegalStateException("File tidak bisa ditulis")
                    stream.use { it.write(content.toByteArray(Charsets.UTF_8)) }
                    result.success(true)
                }
            } else {
                if (uri == null) {
                    result.success(null)
                } else {
                    val stream = contentResolver.openInputStream(uri)
                        ?: throw IllegalStateException("File tidak bisa dibaca")
                    result.success(stream.use { it.readBytes().toString(Charsets.UTF_8) })
                }
            }
        } catch (e: Exception) {
            result.error("io", e.message, null)
        } finally {
            content = ""
        }
    }

    private companion object {
        const val SAVE = 4101
        const val OPEN = 4102
        const val PERMISSION = 4103
    }
}
