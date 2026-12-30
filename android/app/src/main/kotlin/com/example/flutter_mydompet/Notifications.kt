package com.example.flutter_mydompet

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

/** Menjadwalkan dan menampilkan notifikasi. Jadwal disimpan supaya bisa dipasang ulang. */
object Notifications {
    private const val CHANNEL = "pengingat"
    private const val PREFS = "dompetkos_notifications"
    private const val KEY = "schedule"

    /** Mengganti seluruh jadwal lama dengan [items]. */
    fun replace(context: Context, items: List<Map<String, Any>>) {
        cancelAll(context)
        val json = JSONArray()
        for (item in items) json.put(JSONObject(item))
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, json.toString()).apply()
        schedule(context)
    }

    /** Dipakai juga setelah HP dinyalakan ulang. */
    fun schedule(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        for (item in saved(context)) {
            val at = item.getLong("at")
            if (at <= now) continue
            val intent = intent(context, item.getInt("id"))
                .putExtra("title", item.getString("title"))
                .putExtra("body", item.getString("body"))
            // Tidak butuh izin alarm tepat waktu; bisa terlambat beberapa menit.
            alarms.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                at,
                pending(context, item.getInt("id"), intent)
            )
        }
    }

    fun show(context: Context, id: Int, title: String, body: String) {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL, "Pengingat", NotificationManager.IMPORTANCE_DEFAULT
                )
            )
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
            builder.setContentIntent(
                PendingIntent.getActivity(context, 0, it, PendingIntent.FLAG_IMMUTABLE)
            )
        }
        manager.notify(
            id,
            builder.setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .build()
        )
    }

    private fun cancelAll(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (item in saved(context)) {
            val id = item.getInt("id")
            alarms.cancel(pending(context, id, intent(context, id)))
        }
    }

    private fun saved(context: Context): List<JSONObject> {
        val text = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY, null) ?: return emptyList()
        val array = JSONArray(text)
        return List(array.length()) { array.getJSONObject(it) }
    }

    private fun intent(context: Context, id: Int) =
        Intent(context, ReminderReceiver::class.java).putExtra("id", id)

    private fun pending(context: Context, id: Int, intent: Intent): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
}

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Notifications.show(
            context,
            intent.getIntExtra("id", 0),
            intent.getStringExtra("title") ?: return,
            intent.getStringExtra("body") ?: return
        )
    }
}

/** Alarm hilang saat HP dimatikan, jadi dipasang lagi. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            Notifications.schedule(context)
        }
    }
}
