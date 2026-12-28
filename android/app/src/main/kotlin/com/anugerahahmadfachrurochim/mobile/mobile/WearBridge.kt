package com.anugerahahmadfachrurochim.mobile.mobile

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.wear.tiles.TileService
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import kotlin.math.roundToInt

class WearBridge(private val context: Context, messenger: BinaryMessenger) :
    DataClient.OnDataChangedListener {
    private val data: DataClient = Wearable.getDataClient(context)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null

    init {
        MethodChannel(messenger, "fitsense/wear").setMethodCallHandler { call, result ->
            when (call.method) {
                "getPending" -> data
                    .getDataItems(Uri.parse("wear://*/fitsense/outbox"), DataClient.FILTER_PREFIX)
                    .addOnSuccessListener { items ->
                        val list = items.map {
                            mapOf(
                                "uri" to it.uri.toString(),
                                "json" to (DataMapItem.fromDataItem(it).dataMap.getString("json") ?: "")
                            )
                        }
                        items.release()
                        result.success(list)
                    }
                    .addOnFailureListener { result.error("wear_read", it.message, null) }

                "ack" -> {
                    val uri = call.argument<String>("uri")
                    if (uri == null) {
                        result.error("wear_ack", "missing uri", null)
                        return@setMethodCallHandler
                    }
                    data.deleteDataItems(Uri.parse(uri))
                        .addOnSuccessListener { result.success(true) }
                        .addOnFailureListener { result.error("wear_ack", it.message, null) }
                }

                "publish" -> {
                    val path = call.argument<String>("path")
                    val json = call.argument<String>("json")
                    if (path == null || json == null) {
                        result.error("wear_publish", "missing path/json", null)
                        return@setMethodCallHandler
                    }
                    val request = PutDataMapRequest.create(path)
                    request.dataMap.putString("json", json)
                    if (path == "/fitsense/state/summary") {
                        cacheTileSummary(json)
                    }
                    data.putDataItem(request.asPutDataRequest().setUrgent())
                        .addOnSuccessListener { result.success(true) }
                        .addOnFailureListener { result.error("wear_publish", it.message, null) }
                }

                "getState" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("wear_state", "missing path", null)
                        return@setMethodCallHandler
                    }
                    data.getDataItems(Uri.parse("wear://*$path"), DataClient.FILTER_LITERAL)
                        .addOnSuccessListener { items ->
                            val value = items.firstOrNull()?.let {
                                DataMapItem.fromDataItem(it).dataMap.getString("json")
                            }
                            items.release()
                            result.success(value)
                        }
                        .addOnFailureListener { result.error("wear_state", it.message, null) }
                }

                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "fitsense/wear_events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    eventSink = events
                    data.addListener(this@WearBridge)
                }

                override fun onCancel(arguments: Any?) {
                    data.removeListener(this@WearBridge)
                    eventSink = null
                }
            }
        )
    }

    override fun onDataChanged(events: DataEventBuffer) {
        val paths = mutableListOf<String>()
        for (event in events) {
            if (event.type == DataEvent.TYPE_CHANGED) {
                val path = event.dataItem.uri.path ?: continue
                if (path == "/fitsense/state/summary") {
                    DataMapItem.fromDataItem(event.dataItem).dataMap.getString("json")?.let {
                        cacheTileSummary(it)
                    }
                }
                if (path.startsWith("/fitsense/")) {
                    paths.add(path)
                }
            }
        }
        if (paths.isEmpty()) return
        val sink = eventSink ?: return
        mainHandler.post {
            for (path in paths) {
                sink.success(path)
            }
        }
    }

    private fun cacheTileSummary(json: String) {
        try {
            val obj = JSONObject(json)
            val prefs = context.getSharedPreferences(
                FitSenseTileService.TILE_PREFS,
                Context.MODE_PRIVATE,
            )
            prefs.edit()
                .putInt(FitSenseTileService.KEY_ACTIVE_MINUTES, obj.optInt("activeMinutes", 0))
                .putInt(FitSenseTileService.KEY_ACTIVE_TARGET, obj.optInt("activeMinuteTarget", 30))
                .putInt(FitSenseTileService.KEY_CALORIES, obj.optDouble("caloriesBurned", 0.0).roundToInt())
                .putInt(FitSenseTileService.KEY_BPM, obj.optInt("averageHeartRate", 0))
                .apply()
            TileService.getUpdater(context).requestUpdate(FitSenseTileService::class.java)
        } catch (_: Exception) {
            // Best-effort tile refresh.
        }
    }

    fun dispose() {
        data.removeListener(this)
        eventSink = null
    }
}
