package com.example.chainway_r3_rfid

import io.flutter.plugin.common.EventChannel
import android.os.Handler
import android.os.Looper

class TagStreamHandler : EventChannel.StreamHandler {
    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun sendTag(epc: String, rssi: Int, count: Int) {
        mainHandler.post {
            eventSink?.let { sink ->
                val tagData = hashMapOf<String, Any>(
                    "epc" to epc,
                    "rssi" to rssi,
                    "count" to count,
                    "timestamp" to System.currentTimeMillis()
                )
                sink.success(tagData)
            }
        }
    }

    fun sendError(errorCode: String, errorMessage: String) {
        mainHandler.post {
            eventSink?.error(errorCode, errorMessage, null)
        }
    }
}