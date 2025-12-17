package com.example.chainway_r3_rfid

import android.content.Context
import android.hardware.usb.UsbDevice
import android.util.Log
import com.rscja.deviceapi.RFIDWithUHFUSB
import com.rscja.deviceapi.entity.UHFTAGInfo
import com.rscja.deviceapi.interfaces.ConnectionStatus
import java.util.concurrent.atomic.AtomicBoolean

object UhfService {

    private const val TAG = "UhfService"

    private var reader: RFIDWithUHFUSB? = null
    private var appContext: Context? = null

    private var inventoryWorker: InventoryWorker? = null
    private val isInventoryRunning = AtomicBoolean(false)

    fun init(context: Context) {
        if (reader != null) return

        appContext = context.applicationContext
        reader = RFIDWithUHFUSB.getInstance()

        val success = reader?.init(appContext) ?: false
        Log.d(TAG, "SDK init: $success")
    }

    fun isConnected(): Boolean {
        return reader?.connectStatus == ConnectionStatus.CONNECTED
    }

    fun connectUsb(device: UsbDevice? = null): Boolean {
        // USB SDK auto-detects device after permission
        return isConnected()
    }

    fun startInventory(tagCallback: (UHFTAGInfo) -> Unit): Boolean {
        if (!isConnected()) return false
        if (isInventoryRunning.get()) return true

        val started = reader?.startInventoryTag() ?: false
        if (!started) return false

        isInventoryRunning.set(true)

        inventoryWorker = InventoryWorker(
            reader = reader!!,
            runningFlag = isInventoryRunning,
            tagCallback = tagCallback
        )
        inventoryWorker?.start()

        return true
    }

    fun stopInventory(): Boolean {
        if (!isInventoryRunning.get()) return true

        isInventoryRunning.set(false)
        inventoryWorker?.interrupt()
        inventoryWorker = null

        return reader?.stopInventory() ?: false
    }

    fun setPower(power: Int): Boolean {
        return reader?.setPower(power) ?: false
    }

    fun getPower(): Int {
        return reader?.power ?: 0
    }

    fun getVersion(): String {
        return reader?.getVersion() ?: "Unknown"
    }

    fun free() {
        try {
            stopInventory()
            reader?.free()
            reader = null
            Log.d(TAG, "SDK freed")
        } catch (e: Exception) {
            Log.e(TAG, "Free failed: ${e.message}")
        }
    }
}
