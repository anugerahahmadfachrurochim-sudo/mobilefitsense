package com.anugerahahmadfachrurochim.mobilefitsense

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageClient
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter ↔ Android Wearable Data Layer bridge (Bluetooth & Wi-Fi transport
 * managed by Google Play Services). Uses both DataClient (persistent state) and
 * MessageClient (instant low-latency delivery between connected phone & watch).
 */
class WearBridge(private val context: Context, messenger: BinaryMessenger) :
    DataClient.OnDataChangedListener,
    MessageClient.OnMessageReceivedListener {

    private val data: DataClient = Wearable.getDataClient(context)
    private val messages: MessageClient = Wearable.getMessageClient(context)
    private val nodes = Wearable.getNodeClient(context)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null

    init {
        activeInstance = this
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
                        FitSenseWearListenerService.cacheTileSummary(context, json)
                    } else if (path == "/fitsense/state/session") {
                        FitSenseWearListenerService.cacheSession(context, json)
                    } else if (path == "/fitsense/state/unlink") {
                        FitSenseWearListenerService.clearCachedSession(context)
                        data.deleteDataItems(Uri.parse("wear://*/fitsense/state/session"))
                    }
                    if (path == "/fitsense/state/session" ||
                        path == "/fitsense/state/summary" ||
                        path == "/fitsense/request/session" ||
                        path == "/fitsense/state/unlink"
                    ) {
                        broadcastMessage(path, json)
                    }
                    data.putDataItem(request.asPutDataRequest().setUrgent())
                        .addOnSuccessListener { result.success(true) }
                        .addOnFailureListener { result.error("wear_publish", it.message, null) }
                }

                "sendMessage" -> {
                    val path = call.argument<String>("path")
                    val json = call.argument<String>("json") ?: ""
                    if (path == null) {
                        result.error("wear_message", "missing path", null)
                        return@setMethodCallHandler
                    }
                    broadcastMessage(path, json) { count -> result.success(count) }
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
                            if (!value.isNullOrBlank()) {
                                result.success(value)
                            } else if (path == "/fitsense/state/session") {
                                val cached = context
                                    .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                                    .getString("flutter.fitsense_wear_companion_session", null)
                                result.success(cached)
                            } else {
                                result.success(value)
                            }
                        }
                        .addOnFailureListener {
                            if (path == "/fitsense/state/session") {
                                val cached = context
                                    .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                                    .getString("flutter.fitsense_wear_companion_session", null)
                                result.success(cached)
                            } else {
                                result.error("wear_state", it.message, null)
                            }
                        }
                }

                "getConnectedNodes" -> nodes
                    .connectedNodes
                    .addOnSuccessListener { connected ->
                        val list = connected.map {
                            mapOf(
                                "id" to it.id,
                                "displayName" to it.displayName,
                                "isNearby" to it.isNearby,
                            )
                        }
                        result.success(list)
                    }
                    .addOnFailureListener { result.error("wear_nodes", it.message, null) }

                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "fitsense/wear_events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    eventSink = events
                    data.addListener(this@WearBridge)
                    messages.addListener(this@WearBridge)
                }

                override fun onCancel(arguments: Any?) {
                    data.removeListener(this@WearBridge)
                    messages.removeListener(this@WearBridge)
                    eventSink = null
                }
            }
        )
    }

    private fun broadcastMessage(path: String, json: String, onDone: ((Int) -> Unit)? = null) {
        val payload = json.toByteArray(Charsets.UTF_8)
        nodes.connectedNodes
            .addOnSuccessListener { connected ->
                for (node in connected) {
                    messages.sendMessage(node.id, path, payload)
                }
                onDone?.invoke(connected.size)
            }
            .addOnFailureListener {
                onDone?.invoke(0)
            }
    }

    override fun onDataChanged(events: DataEventBuffer) {
        for (event in events) {
            if (event.type == DataEvent.TYPE_CHANGED) {
                val path = event.dataItem.uri.path ?: continue
                if (!path.startsWith("/fitsense/")) continue
                val json = DataMapItem.fromDataItem(event.dataItem).dataMap.getString("json")
                FitSenseWearListenerService.handleIncoming(context, path, json)
            }
        }
    }

    override fun onMessageReceived(messageEvent: MessageEvent) {
        val path = messageEvent.path
        if (!path.startsWith("/fitsense/")) return
        val json = if (messageEvent.data.isEmpty()) null else String(messageEvent.data, Charsets.UTF_8)
        FitSenseWearListenerService.handleIncoming(context, path, json)
    }

    private fun emitPath(path: String) {
        val sink = eventSink ?: return
        mainHandler.post {
            sink.success(path)
        }
    }

    fun dispose() {
        data.removeListener(this)
        messages.removeListener(this)
        eventSink = null
        if (activeInstance === this) activeInstance = null
    }

    companion object {
        @Volatile
        private var activeInstance: WearBridge? = null

        fun dispatchPath(path: String, @Suppress("UNUSED_PARAMETER") json: String?) {
            activeInstance?.emitPath(path)
        }
    }
}
