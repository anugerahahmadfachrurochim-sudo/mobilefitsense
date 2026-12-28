package com.anugerahahmadfachrurochim.mobile.mobile

import android.content.Context
import android.net.Uri
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class WearBridge(context: Context, messenger: BinaryMessenger) {
    private val data: DataClient = Wearable.getDataClient(context)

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
                    data.putDataItem(request.asPutDataRequest().setUrgent())
                        .addOnSuccessListener { result.success(true) }
                        .addOnFailureListener { result.error("wear_publish", it.message, null) }
                }

                else -> result.notImplemented()
            }
        }
    }
}
