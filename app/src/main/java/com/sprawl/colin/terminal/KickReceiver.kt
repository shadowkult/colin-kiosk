package com.sprawl.colin.terminal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * BROADCAST RECEIVER FOR EXTERNAL SOMATIC & TELEMETRY INTENTS
 * ==============================================================================
 * Listens for:
 * - 'com.sprawl.colin.KICK': Fires an immediate LRA haptic pulse
 * - 'com.sprawl.colin.MESSAGE' or 'com.sprawl.colin.MSG': Displays incoming text + double chime
 * - 'com.sprawl.colin.CONFIG': Bakes rig_ip into SharedPreferences without manual typing
 * ==============================================================================
 */
class KickReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val haptic = HapticEngine(context)
        when (intent.action) {
            "com.sprawl.colin.KICK" -> {
                val ms = intent.getLongExtra("duration_ms", 250L)
                haptic.kick(ms)
            }
            "com.sprawl.colin.MESSAGE", "com.sprawl.colin.MSG" -> {
                val author = intent.getStringExtra("author") ?: "DR. JOHN H. WATSON"
                val text = intent.getStringExtra("text") ?: intent.getStringExtra("msg") ?: "Incoming dispatch received."
                val prefs = context.getSharedPreferences("colin_prefs", Context.MODE_PRIVATE)
                prefs.edit()
                    .putString("latest_author", author)
                    .putString("latest_msg", text)
                    .putLong("latest_time", System.currentTimeMillis())
                    .apply()
                haptic.messageAlert()
            }
            "com.sprawl.colin.CONFIG" -> {
                val rigIp = intent.getStringExtra("rig_ip")
                if (!rigIp.isNullOrBlank()) {
                    val prefs = context.getSharedPreferences("colin_prefs", Context.MODE_PRIVATE)
                    prefs.edit().putString("rig_ip", rigIp.trim()).apply()
                    haptic.tap()
                }
            }
        }
    }
}
