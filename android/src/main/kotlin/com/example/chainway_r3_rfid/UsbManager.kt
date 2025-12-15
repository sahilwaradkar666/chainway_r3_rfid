package com.example.chainway_r3_rfid

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager as AndroidUsbManager
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodChannel

class UsbManager(
    private val activity: Activity,
    private val tagStreamHandler: TagStreamHandler
) {
    companion object {
        private const val TAG = "UsbManager"
        private const val ACTION_USB_PERMISSION = "com.example.chainway_r3_rfid.USB_PERMISSION"
    }

    private val context: Context = activity.applicationContext
    private val usbManager: AndroidUsbManager = context.getSystemService(Context.USB_SERVICE) as AndroidUsbManager
    private val mainHandler = Handler(Looper.getMainLooper())

    private var isConnected = false
    private var isInventoryRunning = false
    private var usbDevice: UsbDevice? = null

    // Chainway USB SDK objects
    // private var uhfReaderUsb: UHFReaderUsb? = null

    private val usbReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val action = intent.action
            when (action) {
                ACTION_USB_PERMISSION -> {
                    synchronized(this) {
                        val device = intent.getParcelableExtra<UsbDevice>(AndroidUsbManager.EXTRA_DEVICE)
                        if (intent.getBooleanExtra(AndroidUsbManager.EXTRA_PERMISSION_GRANTED, false)) {
                            device?.let { connectToUsbDevice(it) }
                        } else {
                            Log.e(TAG, "USB permission denied")
                        }
                    }
                }
                AndroidUsbManager.ACTION_USB_DEVICE_DETACHED -> {
                    val device = intent.getParcelableExtra<UsbDevice>(AndroidUsbManager.EXTRA_DEVICE)
                    if (device != null && device == usbDevice) {
                        disconnect()
                    }
                }
            }
        }
    }

    init {
        val filter = IntentFilter().apply {
            addAction(ACTION_USB_PERMISSION)
            addAction(AndroidUsbManager.ACTION_USB_DEVICE_DETACHED)
        }
        context.registerReceiver(usbReceiver, filter)
        initializeSDK()
    }

    private fun initializeSDK() {
        try {
            // Initialize Chainway USB SDK
            // uhfReaderUsb = UHFReaderUsb.getInstance()
            Log.d(TAG, "USB SDK initialized")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to initialize USB SDK: ${e.message}")
        }
    }

    fun connect(result: MethodChannel.Result) {
        val deviceList = usbManager.deviceList

        if (deviceList.isEmpty()) {
            result.error("NO_DEVICE", "No USB device found", null)
            return
        }

        // Find Chainway R3 device
        var chainwayDevice: UsbDevice? = null
        for (device in deviceList.values) {
            // Replace with actual Chainway VID/PID
            // Example: if (device.vendorId == 0x1234 && device.productId == 0x5678)
            // For now, take the first device
            chainwayDevice = device
            break
        }

        if (chainwayDevice == null) {
            result.error("NO_CHAINWAY_DEVICE", "No Chainway R3 device found", null)
            return
        }

        // Request USB permission
        val permissionIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(ACTION_USB_PERMISSION),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        if (!usbManager.hasPermission(chainwayDevice)) {
            usbManager.requestPermission(chainwayDevice, permissionIntent)
            result.success(null)
        } else {
            connectToUsbDevice(chainwayDevice)
            result.success(isConnected)
        }
    }

    private fun connectToUsbDevice(device: UsbDevice) {
        usbDevice = device

        try {
            // Implement USB connection using Chainway SDK
            // val connection = usbManager.openDevice(device)
            // connection?.let {
            //     val success = uhfReaderUsb?.connect(it, device) ?: false
            //     isConnected = success
            // }

            // Temporary simulation
            isConnected = true
            Log.d(TAG, "Connected to USB device: ${device.deviceName}")
        } catch (e: Exception) {
            Log.e(TAG, "USB connection failed: ${e.message}")
            isConnected = false
        }
    }

    fun disconnect() {
        try {
            // Implement disconnect
            // uhfReaderUsb?.disconnect()

            isConnected = false
            isInventoryRunning = false
            usbDevice = null
            Log.d(TAG, "USB disconnected")
        } catch (e: Exception) {
            Log.e(TAG, "USB disconnect failed: ${e.message}")
        }
    }

    fun isConnected(): Boolean = isConnected

    fun startInventory(result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }

        if (isInventoryRunning) {
            result.success(false)
            return
        }

        try {
            // Implement start inventory
            isInventoryRunning = true
            result.success(true)

            // Temporary simulation
            Thread {
                var count = 0
                while (isInventoryRunning) {
                    try {
                        Thread.sleep(300)
                        count++

                        val epc = "E280%016d".format(count)
                        val rssi = -45 - (count % 25)

                        tagStreamHandler.sendTag(epc, rssi, count)
                    } catch (e: InterruptedException) {
                        break
                    }
                }
            }.start()

            Log.d(TAG, "USB inventory started")
        } catch (e: Exception) {
            Log.e(TAG, "Start inventory failed: ${e.message}")
            result.success(false)
        }
    }

    fun stopInventory(result: MethodChannel.Result) {
        try {
            isInventoryRunning = false
            result.success(true)
            Log.d(TAG, "USB inventory stopped")
        } catch (e: Exception) {
            Log.e(TAG, "Stop inventory failed: ${e.message}")
            result.success(false)
        }
    }

    fun setPower(power: Int, result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success(true)
    }

    fun getPower(result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success(30)
    }

    fun setFrequency(frequency: Double, result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success(true)
    }

    fun getReaderVersion(result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success("R3-USB v1.0.0")
    }

    fun readTag(epc: String, memoryBank: Int, address: Int, length: Int, result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success("0123456789ABCDEF")
    }

    fun writeTag(epc: String, memoryBank: Int, address: Int, data: String, result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success(true)
    }

    fun lockTag(epc: String, lockType: Int, result: MethodChannel.Result) {
        if (!isConnected) {
            result.error("NOT_CONNECTED", "Device not connected", null)
            return
        }
        result.success(true)
    }

    fun cleanup() {
        stopInventory(object : MethodChannel.Result {
            override fun success(result: Any?) {}
            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {}
            override fun notImplemented() {}
        })
        disconnect()

        try {
            context.unregisterReceiver(usbReceiver)
        } catch (e: Exception) {
            Log.e(TAG, "Error unregistering receiver: ${e.message}")
        }

        // Cleanup SDK resources
        // uhfReaderUsb?.release()
    }
}