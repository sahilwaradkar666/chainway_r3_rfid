package com.example.chainway_r3_rfid

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import android.os.Build
import android.util.Log

class UsbReceiver(
    private val context: Context
) : BroadcastReceiver() {

    companion object {
        const val ACTION_USB_PERMISSION =
            "com.example.chainway_r3_rfid.USB_PERMISSION"
    }

    private val usbManager =
        context.getSystemService(Context.USB_SERVICE) as UsbManager

    fun register() {
        val filter = IntentFilter().apply {
            addAction(UsbManager.ACTION_USB_DEVICE_ATTACHED)
            addAction(UsbManager.ACTION_USB_DEVICE_DETACHED)
            addAction(ACTION_USB_PERMISSION)
        }
        context.registerReceiver(this, filter)
    }

    fun unregister() {
        try {
            context.unregisterReceiver(this)
        } catch (_: Exception) {
        }
    }

    override fun onReceive(ctx: Context?, intent: Intent?) {
        val action = intent?.action ?: return

        when (action) {
            UsbManager.ACTION_USB_DEVICE_ATTACHED -> {
                val device =
                    intent.getParcelableExtra<UsbDevice>(UsbManager.EXTRA_DEVICE)
                Log.d("UsbReceiver", "USB attached: $device")
                requestPermission(device)
            }

            UsbManager.ACTION_USB_DEVICE_DETACHED -> {
                Log.d("UsbReceiver", "USB detached")
                UhfService.stopInventory()
                UhfService.free()
            }

            ACTION_USB_PERMISSION -> {
                synchronized(this) {
                    val device =
                        intent.getParcelableExtra<UsbDevice>(UsbManager.EXTRA_DEVICE)
                    val granted =
                        intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false)

                    Log.d("UsbReceiver", "Permission result: $granted")

                    if (granted) {
                        UhfService.init(context)
                        UhfService.connectUsb(device)
                    }
                }
            }
        }
    }

    private fun requestPermission(device: UsbDevice?) {
        if (device == null) return

        if (usbManager.hasPermission(device)) {
            UhfService.init(context)
            UhfService.connectUsb(device)
            return
        }

        val flags =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S)
                PendingIntent.FLAG_MUTABLE
            else 0

        val permissionIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(ACTION_USB_PERMISSION),
            flags
        )

        usbManager.requestPermission(device, permissionIntent)
    }
}
