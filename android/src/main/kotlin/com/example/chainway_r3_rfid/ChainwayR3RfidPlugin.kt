package com.example.chainway_r3_rfid

import android.app.Activity
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class ChainwayR3RfidPlugin: FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var methodChannel: MethodChannel
    private lateinit var tagEventChannel: EventChannel
    private lateinit var bleEventChannel: EventChannel

    private var activity: Activity? = null
    private var bleManager: BleManager? = null
    private var usbManager: UsbManager? = null
    private var tagStreamHandler: TagStreamHandler? = null
    private var bleDeviceStreamHandler: BleDeviceStreamHandler? = null

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        val context = flutterPluginBinding.applicationContext

        methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "chainway_r3_rfid")
        methodChannel.setMethodCallHandler(this)

        tagEventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "chainway_r3_rfid/tags")
        tagStreamHandler = TagStreamHandler()
        tagEventChannel.setStreamHandler(tagStreamHandler)

        bleEventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "chainway_r3_rfid/ble_devices")
        bleDeviceStreamHandler = BleDeviceStreamHandler()
        bleEventChannel.setStreamHandler(bleDeviceStreamHandler)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "connectBle" -> {
                val deviceAddress = call.argument<String>("deviceAddress")
                if (deviceAddress != null) {
                    connectBle(deviceAddress, result)
                } else {
                    result.error("INVALID_ARGUMENT", "Device address is required", null)
                }
            }
            "connectUsb" -> connectUsb(result)
            "disconnect" -> disconnect(result)
            "getConnectionState" -> getConnectionState(result)
            "startBleScan" -> startBleScan(result)
            "stopBleScan" -> stopBleScan(result)
            "startInventory" -> startInventory(result)
            "stopInventory" -> stopInventory(result)
            "setPower" -> {
                val power = call.argument<Int>("power")
                if (power != null) {
                    setPower(power, result)
                } else {
                    result.error("INVALID_ARGUMENT", "Power value is required", null)
                }
            }
            "getPower" -> getPower(result)
            "setFrequency" -> {
                val frequency = call.argument<Double>("frequency")
                if (frequency != null) {
                    setFrequency(frequency, result)
                } else {
                    result.error("INVALID_ARGUMENT", "Frequency value is required", null)
                }
            }
            "getReaderVersion" -> getReaderVersion(result)
            "readTag" -> readTag(call, result)
            "writeTag" -> writeTag(call, result)
            "lockTag" -> lockTag(call, result)
            else -> result.notImplemented()
        }
    }

    private fun connectBle(deviceAddress: String, result: Result) {
        if (bleManager == null) {
            tagStreamHandler?.let { handler ->
                bleManager = BleManager(
                    activity?.applicationContext ?: return result.error("NO_CONTEXT", "Context not available", null),
                    handler
                )
            }
        }
        bleManager?.connect(deviceAddress, result)
    }

    private fun connectUsb(result: Result) {
        if (activity == null) {
            result.error("NO_ACTIVITY", "Activity not available", null)
            return
        }
        if (usbManager == null) {
            tagStreamHandler?.let { handler ->
                usbManager = UsbManager(activity!!, handler)
            }
        }
        usbManager?.connect(result)
    }

    private fun disconnect(result: Result) {
        bleManager?.disconnect()
        usbManager?.disconnect()
        result.success(true)
    }

    private fun getConnectionState(result: Result) {
        val state = when {
            bleManager?.isConnected() == true -> "connected"
            usbManager?.isConnected() == true -> "connected"
            else -> "disconnected"
        }
        result.success(state)
    }

    private fun startBleScan(result: Result) {
        if (bleManager == null) {
            tagStreamHandler?.let { handler ->
                bleManager = BleManager(
                    activity?.applicationContext ?: return result.error("NO_CONTEXT", "Context not available", null),
                    handler
                )
            }
        }
        bleDeviceStreamHandler?.let { handler ->
            bleManager?.startScan(handler)
        }
        result.success(null)
    }

    private fun stopBleScan(result: Result) {
        bleManager?.stopScan()
        result.success(null)
    }

    private fun startInventory(result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.startInventory(result)
            usbManager?.isConnected() == true -> usbManager?.startInventory(result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun stopInventory(result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.stopInventory(result)
            usbManager?.isConnected() == true -> usbManager?.stopInventory(result)
            else -> result.success(false)
        }
    }

    private fun setPower(power: Int, result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.setPower(power, result)
            usbManager?.isConnected() == true -> usbManager?.setPower(power, result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun getPower(result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.getPower(result)
            usbManager?.isConnected() == true -> usbManager?.getPower(result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun setFrequency(frequency: Double, result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.setFrequency(frequency, result)
            usbManager?.isConnected() == true -> usbManager?.setFrequency(frequency, result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun getReaderVersion(result: Result) {
        when {
            bleManager?.isConnected() == true -> bleManager?.getReaderVersion(result)
            usbManager?.isConnected() == true -> usbManager?.getReaderVersion(result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun readTag(call: MethodCall, result: Result) {
        val epc = call.argument<String>("epc")
        val memoryBank = call.argument<Int>("memoryBank")
        val address = call.argument<Int>("address")
        val length = call.argument<Int>("length")

        if (epc == null || memoryBank == null || address == null || length == null) {
            result.error("INVALID_ARGUMENT", "Missing required arguments", null)
            return
        }

        when {
            bleManager?.isConnected() == true -> bleManager?.readTag(epc, memoryBank, address, length, result)
            usbManager?.isConnected() == true -> usbManager?.readTag(epc, memoryBank, address, length, result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun writeTag(call: MethodCall, result: Result) {
        val epc = call.argument<String>("epc")
        val memoryBank = call.argument<Int>("memoryBank")
        val address = call.argument<Int>("address")
        val data = call.argument<String>("data")

        if (epc == null || memoryBank == null || address == null || data == null) {
            result.error("INVALID_ARGUMENT", "Missing required arguments", null)
            return
        }

        when {
            bleManager?.isConnected() == true -> bleManager?.writeTag(epc, memoryBank, address, data, result)
            usbManager?.isConnected() == true -> usbManager?.writeTag(epc, memoryBank, address, data, result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    private fun lockTag(call: MethodCall, result: Result) {
        val epc = call.argument<String>("epc")
        val lockType = call.argument<Int>("lockType")

        if (epc == null || lockType == null) {
            result.error("INVALID_ARGUMENT", "Missing required arguments", null)
            return
        }

        when {
            bleManager?.isConnected() == true -> bleManager?.lockTag(epc, lockType, result)
            usbManager?.isConnected() == true -> usbManager?.lockTag(epc, lockType, result)
            else -> result.error("NOT_CONNECTED", "Device not connected", null)
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        tagEventChannel.setStreamHandler(null)
        bleEventChannel.setStreamHandler(null)

        bleManager?.cleanup()
        usbManager?.cleanup()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}