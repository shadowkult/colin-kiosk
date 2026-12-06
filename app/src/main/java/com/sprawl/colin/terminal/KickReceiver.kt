package com.sprawl.colin.terminal

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * SOVEREIGN BROADCAST RECEIVER FOR EXTERNAL SOMATIC & CONFIG INTENTS
 * ==============================================================================
 * Listens for:
 * - 'com.sprawl.colin.KICK': Fires an immediate direct LRA haptic pulse
 * - 'com.sprawl.colin.MESSAGE': Triggers the distinctive double message chime
 * - 'com.sprawl.colin.CONFIG': Sets Rig LAN IP without on-wrist typing
 * - 'com.sprawl.colin.MSG': Immediately displays incoming Council dispatches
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
            "com.sprawl.colin.MESSAGE" -> {
                haptic.messageAlert()
            }
            "com.sprawl.colin.CONFIG" -> {
                val newIp = intent.getStringExtra("rig_ip")?.trim()
                if (!newIp.isNullOrEmpty()) {
                    val prefs = context.getSharedPreferences("colin_prefs", Context.MODE_PRIVATE)
                    prefs.edit().putString("rig_ip", newIp).apply()
                    haptic.tap()
                    // Forward to running activity if active
                    val notifyIntent = Intent("com.sprawl.colin.INTERNAL_RECONFIG").apply {
                        putExtra("rig_ip", newIp)
                        setPackage(context.packageName)
                    }
                    context.sendBroadcast(notifyIntent)
                }
            }
            "com.sprawl.colin.MSG" -> {
                val sender = intent.getStringExtra("sender") ?: "COUNCIL"
                val text = intent.getStringExtra("text") ?: ""
                if (text.isNotEmpty()) {
                    haptic.messageAlert()
                    val popupIntent = Intent("com.sprawl.colin.INTERNAL_POPUP").apply {
                        putExtra("sender", sender)
                        putExtra("text", text)
                        setPackage(context.packageName)
                    }
                    context.sendBroadcast(popupIntent)
                }
            }
        }
    }
}
