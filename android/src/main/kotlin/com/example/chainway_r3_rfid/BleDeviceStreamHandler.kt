package com.example.chainway_r3_rfid

import io.flutter.plugin.common.EventChannel
import android.os.Handler
import android.os.Looper

class BleDeviceStreamHandler : EventChannel.StreamHandler {
    private var eventSink: EventChannel.EventSink? = null
    private val devices = mutableListOf<String>()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        sendDevices()
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    fun addDevice(deviceInfo: String) {
        mainHandler.post {
            if (!devices.contains(deviceInfo)) {
                devices.add(deviceInfo)
                sendDevices()
            }
        }
    }

    fun clearDevices() {
        mainHandler.post {
            devices.clear()
            sendDevices()
        }
    }

    private fun sendDevices() {
        eventSink?.success(ArrayList(devices))
    }
}