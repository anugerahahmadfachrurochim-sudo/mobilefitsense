package com.anugerahahmadfachrurochim.mobilefitsense

import android.Manifest
import android.app.Activity
import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

/**
 * Exposes Wear OS form-factor detection, runtime body-sensor permissions,
 * keep-screen-on control, and direct heart-rate / step-counter streams so
 * this single Flutter app can act as a standalone smartwatch fitness app.
 */
class WearSensorBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) {
    private val sensorManager =
        activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val uiModeManager =
        activity.getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager

    private var pendingHeartRatePermission: MethodChannel.Result? = null
    private var pendingActivityPermission: MethodChannel.Result? = null
    private var heartRateListener: SensorEventListener? = null
    private var stepListener: SensorEventListener? = null

    init {
        MethodChannel(messenger, DEVICE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDeviceInfo" -> result.success(deviceInfo())
                "checkHeartRatePermission" -> result.success(hasHeartRatePermission())
                "requestHeartRatePermission" -> requestHeartRatePermission(result)
                "checkActivityPermission" -> result.success(hasActivityPermission())
                "requestActivityPermission" -> requestActivityPermission(result)
                "setKeepScreenOn" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    activity.runOnUiThread {
                        if (enabled) {
                            activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, HEART_RATE_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    startHeartRateStream(events)
                }

                override fun onCancel(arguments: Any?) {
                    stopHeartRateStream()
                }
            }
        )

        EventChannel(messenger, STEPS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    startStepStream(events)
                }

                override fun onCancel(arguments: Any?) {
                    stopStepStream()
                }
            }
        )
    }

    private fun deviceInfo(): Map<String, Any> {
        val isWatch =
            uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_WATCH ||
                activity.packageManager.hasSystemFeature(PackageManager.FEATURE_WATCH)
        val isRound = activity.resources.configuration.isScreenRound
        val hasHeartRate = sensorManager.getDefaultSensor(Sensor.TYPE_HEART_RATE) != null
        val hasStepCounter = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null
        return mapOf(
            "isWatch" to isWatch,
            "isRound" to isRound,
            "hasHeartRateSensor" to hasHeartRate,
            "hasStepCounter" to hasStepCounter,
            "sdkInt" to Build.VERSION.SDK_INT,
        )
    }

    private fun heartRatePermissionName(): String =
        if (Build.VERSION.SDK_INT >= 36) {
            READ_HEART_RATE_PERMISSION
        } else {
            Manifest.permission.BODY_SENSORS
        }

    private fun hasHeartRatePermission(): Boolean {
        val permission = heartRatePermissionName()
        return ContextCompat.checkSelfPermission(activity, permission) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun requestHeartRatePermission(result: MethodChannel.Result) {
        if (hasHeartRatePermission()) {
            result.success(true)
            return
        }
        if (pendingHeartRatePermission != null) {
            result.error("permission_in_progress", "Permission request already running", null)
            return
        }
        pendingHeartRatePermission = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(heartRatePermissionName()),
            REQUEST_HEART_RATE_PERMISSION,
        )
    }

    private fun hasActivityPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.ACTIVITY_RECOGNITION,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestActivityPermission(result: MethodChannel.Result) {
        if (hasActivityPermission()) {
            result.success(true)
            return
        }
        if (pendingActivityPermission != null) {
            result.error("permission_in_progress", "Permission request already running", null)
            return
        }
        pendingActivityPermission = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
            REQUEST_ACTIVITY_PERMISSION,
        )
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray): Boolean {
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        return when (requestCode) {
            REQUEST_HEART_RATE_PERMISSION -> {
                pendingHeartRatePermission?.success(granted)
                pendingHeartRatePermission = null
                true
            }
            REQUEST_ACTIVITY_PERMISSION -> {
                pendingActivityPermission?.success(granted)
                pendingActivityPermission = null
                true
            }
            else -> false
        }
    }

    private fun startHeartRateStream(events: EventChannel.EventSink) {
        stopHeartRateStream()
        val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_HEART_RATE)
        if (sensor == null) {
            events.error("sensor_unavailable", "Heart rate sensor is not available", null)
            return
        }
        if (!hasHeartRatePermission()) {
            events.error("permission_denied", "Heart rate permission not granted", null)
            return
        }
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                val raw = event.values.firstOrNull() ?: return
                val bpm = raw.roundToInt()
                if (bpm <= 0) return
                activity.runOnUiThread {
                    events.success(
                        mapOf(
                            "bpm" to bpm,
                            "accuracy" to event.accuracy,
                            "timestampMs" to System.currentTimeMillis(),
                        )
                    )
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                // Accuracy is included on each reading.
            }
        }
        val registered = sensorManager.registerListener(
            listener,
            sensor,
            SensorManager.SENSOR_DELAY_NORMAL,
        )
        if (!registered) {
            events.error("sensor_failed", "Could not register heart rate sensor", null)
            return
        }
        heartRateListener = listener
    }

    private fun stopHeartRateStream() {
        heartRateListener?.let { sensorManager.unregisterListener(it) }
        heartRateListener = null
    }

    private fun startStepStream(events: EventChannel.EventSink) {
        stopStepStream()
        val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        if (sensor == null) {
            events.error("sensor_unavailable", "Step counter sensor is not available", null)
            return
        }
        if (!hasActivityPermission()) {
            events.error("permission_denied", "Activity recognition permission not granted", null)
            return
        }
        var baseline: Int? = null
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                val total = (event.values.firstOrNull() ?: return).roundToInt()
                val start = baseline ?: total.also { baseline = it }
                val delta = (total - start).coerceAtLeast(0)
                activity.runOnUiThread {
                    events.success(
                        mapOf(
                            "total" to total,
                            "delta" to delta,
                            "timestampMs" to System.currentTimeMillis(),
                        )
                    )
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
                // Step counter emits cumulative totals only.
            }
        }
        val registered = sensorManager.registerListener(
            listener,
            sensor,
            SensorManager.SENSOR_DELAY_UI,
        )
        if (!registered) {
            events.error("sensor_failed", "Could not register step counter sensor", null)
            return
        }
        stepListener = listener
    }

    private fun stopStepStream() {
        stepListener?.let { sensorManager.unregisterListener(it) }
        stepListener = null
    }

    fun dispose() {
        stopHeartRateStream()
        stopStepStream()
        pendingHeartRatePermission = null
        pendingActivityPermission = null
    }

    companion object {
        private const val DEVICE_CHANNEL = "fitsense/wear_device"
        private const val HEART_RATE_CHANNEL = "fitsense/wear_heart_rate"
        private const val STEPS_CHANNEL = "fitsense/wear_steps"
        private const val READ_HEART_RATE_PERMISSION = "android.permission.health.READ_HEART_RATE"
        private const val REQUEST_HEART_RATE_PERMISSION = 9401
        private const val REQUEST_ACTIVITY_PERMISSION = 9402
    }
}
