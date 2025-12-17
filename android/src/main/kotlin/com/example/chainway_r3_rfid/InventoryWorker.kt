package com.example.chainway_r3_rfid

import android.util.Log
import com.rscja.deviceapi.RFIDWithUHFUSB
import com.rscja.deviceapi.entity.UHFTAGInfo
import java.util.concurrent.atomic.AtomicBoolean

class InventoryWorker(
    private val reader: RFIDWithUHFUSB,
    private val runningFlag: AtomicBoolean,
    private val tagCallback: (UHFTAGInfo) -> Unit
) : Thread("InventoryWorker") {

    override fun run() {
        Log.d("InventoryWorker", "Inventory thread started")

        while (runningFlag.get() && !isInterrupted) {
            try {
                // 🔥 REAL SDK CALL (NO SIMULATION)
                val tag: UHFTAGInfo? = reader.readTagFromBuffer()

                if (tag != null) {
                    tagCallback(tag)
                } else {
                    // Prevent CPU burn
                    sleep(20)
                }

            } catch (e: InterruptedException) {
                interrupt()
            } catch (e: Exception) {
                Log.e("InventoryWorker", "Read error: ${e.message}")
            }
        }

        Log.d("InventoryWorker", "Inventory thread stopped")
    }
}
