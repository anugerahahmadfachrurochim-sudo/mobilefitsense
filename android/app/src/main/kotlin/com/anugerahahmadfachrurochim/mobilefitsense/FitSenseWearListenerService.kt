package com.anugerahahmadfachrurochim.mobilefitsense

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import androidx.wear.tiles.TileService
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.WearableListenerService
import org.json.JSONObject
import kotlin.math.roundToInt

/**
 * Background listener for Wear OS Data Layer events transported over
 * Bluetooth / Wi-Fi by Google Play Services.
 *
 * Persists incoming phone session (including the scoped Wear OS device token)
 * and daily tile summary even when the Flutter UI is not currently open, and
 * forwards events live to [WearBridge] when it is active.
 */
class FitSenseWearListenerService : WearableListenerService() {

    override fun onDataChanged(dataEvents: DataEventBuffer) {
        for (event in dataEvents) {
            if (event.type != DataEvent.TYPE_CHANGED) continue
            val path = event.dataItem.uri.path ?: continue
            if (!path.startsWith("/fitsense/")) continue
            val json = DataMapItem.fromDataItem(event.dataItem).dataMap.getString("json")
            handleIncoming(this, path, json)
        }
    }

    override fun onMessageReceived(messageEvent: MessageEvent) {
        val path = messageEvent.path
        if (!path.startsWith("/fitsense/")) return
        val json = if (messageEvent.data.isEmpty()) null else String(messageEvent.data, Charsets.UTF_8)
        handleIncoming(this, path, json)
    }

    companion object {
        private const val FLUTTER_PREFS = "FlutterSharedPreferences"
        private const val KEY_LINKED_ACCOUNT = "flutter.fitsense_wear_linked_account"
        private const val KEY_COMPANION_SESSION = "flutter.fitsense_wear_companion_session"

        fun handleIncoming(context: Context, path: String, json: String?) {
            when (path) {
                "/fitsense/state/session" -> {
                    if (!json.isNullOrBlank()) {
                        cacheSession(context, json)
                    }
                }
                "/fitsense/state/summary" -> {
                    if (!json.isNullOrBlank()) {
                        cacheTileSummary(context, json)
                    }
                }
                "/fitsense/state/unlink" -> {
                    clearCachedSession(context)
                }
            }
            WearBridge.dispatchPath(path, json)
        }

        fun cacheSession(context: Context, json: String) {
            try {
                val obj = JSONObject(json)
                val ownerUid = obj.optString("ownerUid", "")
                val email = obj.optString("email", "")
                val displayName = obj.optString("displayName", "")
                val deviceToken = obj.optString("deviceToken", "")
                val deviceId = obj.optString("deviceId", "wear_bt")

                val isWatch = context.packageManager.hasSystemFeature(PackageManager.FEATURE_WATCH)
                val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
                val editor = prefs.edit()
                editor.putString(KEY_COMPANION_SESSION, json)
                if (isWatch && ownerUid.isNotEmpty() && deviceToken.isNotEmpty()) {
                    val linked = JSONObject()
                        .put("deviceId", deviceId)
                        .put("deviceToken", deviceToken)
                        .put("uid", ownerUid)
                        .put("email", email)
                        .put("displayName", displayName)
                    if (obj.has("updatedAt")) {
                        linked.put("linkedAt", obj.optString("updatedAt"))
                    }
                    editor.putString(KEY_LINKED_ACCOUNT, linked.toString())
                }
                editor.apply()
            } catch (_: Exception) {
                // Best-effort local persistence.
            }
        }

        fun clearCachedSession(context: Context) {
            try {
                val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
                prefs.edit()
                    .remove(KEY_LINKED_ACCOUNT)
                    .remove(KEY_COMPANION_SESSION)
                    .apply()
            } catch (_: Exception) {
                // Best-effort cleanup.
            }
        }

        fun cacheTileSummary(context: Context, json: String) {
            try {
                val obj = JSONObject(json)
                val prefs = context.getSharedPreferences(
                    FitSenseTileService.TILE_PREFS,
                    Context.MODE_PRIVATE,
                )
                prefs.edit()
                    .putInt(FitSenseTileService.KEY_ACTIVE_MINUTES, obj.optInt("activeMinutes", 0))
                    .putInt(FitSenseTileService.KEY_ACTIVE_TARGET, obj.optInt("activeMinuteTarget", 0))
                    .putInt(FitSenseTileService.KEY_CALORIES, obj.optDouble("caloriesBurned", 0.0).roundToInt())
                    .putInt(FitSenseTileService.KEY_BPM, obj.optInt("averageHeartRate", 0))
                    .apply()
                TileService.getUpdater(context).requestUpdate(FitSenseTileService::class.java)
            } catch (_: Exception) {
                // Best-effort tile refresh.
            }
        }

        /** Optional helper for future wake-up handling. */
        @Suppress("unused")
        fun wakeIntent(context: Context): Intent = Intent(context, MainActivity::class.java)
    }
}
