package com.example.chainway_r3_rfid

import android.content.Context
import androidx.annotation.NonNull
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler

class ChainwayR3RfidPlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private lateinit var tagStreamHandler: TagStreamHandler
    private lateinit var usbReceiver: UsbReceiver
    private lateinit var context: Context


    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext

        tagStreamHandler = TagStreamHandler()
        usbReceiver = UsbReceiver(context)

        methodChannel = MethodChannel(
            binding.binaryMessenger,
            "chainway_r3_rfid/methods"
        )
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(
            binding.binaryMessenger,
            "chainway_r3_rfid/tags"
        )
        eventChannel.setStreamHandler(tagStreamHandler)

        UhfService.init(context)
        usbReceiver.register()
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        usbReceiver.unregister()
        UhfService.free()

        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {

            "startInventory" -> {
                val success = UhfService.startInventory { tag ->
                    tagStreamHandler.emitTag(tag)
                }
                result.success(success)
            }

            "stopInventory" -> {
                result.success(UhfService.stopInventory())
            }

            "setPower" -> {
                val power = call.argument<Int>("power") ?: 30
                result.success(UhfService.setPower(power))
            }

            "getPower" -> {
                result.success(UhfService.getPower())
            }

            "getVersion" -> {
                result.success(UhfService.getVersion())
            }

            else -> result.notImplemented()
        }
    }
}
