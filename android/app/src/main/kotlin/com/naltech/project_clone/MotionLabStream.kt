package com.naltech.project_clone

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import android.view.WindowManager
import io.flutter.plugin.common.EventChannel

/** A screen-scoped, 30 Hz sensor stream. No background collection. */
class MotionLabStream(private val context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var sink: EventChannel.EventSink? = null
    private var paused = false
    private val lastSent = mutableMapOf<Int, Long>()

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        start()
    }

    private fun start() {
        if (paused || sink == null) return
        manager.unregisterListener(this)
        lastSent.clear()
        val accel = manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        val gyro = manager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
        val hasAccel = accel != null && manager.registerListener(this, accel, 33333)
        val hasGyro = gyro != null && manager.registerListener(this, gyro, 33333)
        sink?.success(mapOf("kind" to "availability", "accelerometer" to hasAccel, "gyroscope" to hasGyro))
    }

    fun pause() {
        paused = true
        manager.unregisterListener(this)
    }

    fun resume() {
        paused = false
        start()
    }

    override fun onCancel(arguments: Any?) {
        manager.unregisterListener(this)
        lastSent.clear()
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        val previous = lastSent[event.sensor.type] ?: 0L
        if (event.timestamp - previous < 30000000L) return
        lastSent[event.sensor.type] = event.timestamp
        val rawX = event.values[0].toDouble()
        val rawY = event.values[1].toDouble()
        @Suppress("DEPRECATION")
        val rotation = (context.getSystemService(Context.WINDOW_SERVICE) as WindowManager).defaultDisplay.rotation
        val (x, y) = when (rotation) {
            Surface.ROTATION_90 -> Pair(-rawY, rawX)
            Surface.ROTATION_180 -> Pair(-rawX, -rawY)
            Surface.ROTATION_270 -> Pair(rawY, -rawX)
            else -> Pair(rawX, rawY)
        }
        sink?.success(mapOf(
            "kind" to if (event.sensor.type == Sensor.TYPE_ACCELEROMETER) "accelerometer" else "gyroscope",
            "x" to x, "y" to y, "z" to event.values[2].toDouble()
        ))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
}
