package com.example.flutter_mydompet

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Menyimpan dan membuka file lewat pemilih file bawaan Android, tanpa izin penyimpanan. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var content: String = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dompetkos/files")
            .setMethodCallHandler { call, result -> handle(call, result) }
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
    }
}
