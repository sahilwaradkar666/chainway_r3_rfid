package com.example.chainway_r3_rfid

import android.os.Handler
import android.os.Looper
import com.rscja.deviceapi.entity.UHFTAGInfo
import io.flutter.plugin.common.EventChannel

class TagStreamHandler : EventChannel.StreamHandler {

    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun emitTag(tag: UHFTAGInfo) {
        val data = mapOf(
            "epc" to tag.epc,
            "rssi" to tag.rssi
        )

        mainHandler.post {
            eventSink?.success(data)
        }
    }
}
