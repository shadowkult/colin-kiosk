package com.sprawl.colin.terminal

import org.json.JSONArray
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

data class InboxItem(
    val id: Int,
    val sender: String,
    val text: String,
    val timestamp: Long
)

/**
 * DETERMINISTIC HTTP CLIENT FOR WRIST_LINK DAEMON (PORT 8765)
 * ==============================================================================
 * Connects outbound over local Wi-Fi. Supports bi-directional messaging,
 * sensor streaming, and status verification. Zero third-party dependencies.
 * ==============================================================================
 */
class RigClient(private var rigHostIp: String = "192.168.1.185", private val port: Int = 8765) {

    fun updateHost(newIp: String) {
        rigHostIp = newIp.trim()
    }

    fun getHostIp(): String = rigHostIp

    fun checkStatus(reqId: Int, timeoutMs: Int = 3000, onResult: (Result<String>) -> Unit) {
        thread {
            val urlString = "http://$rigHostIp:$port/status?req_id=$reqId"
            val result = runCatching {
                val conn = URL(urlString).openConnection() as HttpURLConnection
                conn.connectTimeout = timeoutMs
                conn.readTimeout = timeoutMs
                conn.requestMethod = "GET"
                try {
                    conn.inputStream.bufferedReader().use { it.readText() }
                } finally {
                    conn.disconnect()
                }
            }
            onResult(result)
        }
    }

    fun pushTelemetry(
        reqId: Int,
        hr: Int,
        rmssd: Int,
        timeoutMs: Int = 3000,
        onResult: (Result<String>) -> Unit
    ) {
        thread {
            val urlString = "http://$rigHostIp:$port/telemetry"
            val jsonPayload = """{"req_id":$reqId,"hr":$hr,"rmssd":$rmssd}"""
            val result = runCatching {
                val conn = URL(urlString).openConnection() as HttpURLConnection
                conn.connectTimeout = timeoutMs
                conn.readTimeout = timeoutMs
                conn.requestMethod = "POST"
                conn.doOutput = true
                conn.setRequestProperty("Content-Type", "application/json; charset=utf-8")
                
                try {
                    OutputStreamWriter(conn.outputStream, "UTF-8").use { writer ->
                        writer.write(jsonPayload)
                        writer.flush()
                    }
                    conn.inputStream.bufferedReader().use { it.readText() }
                } finally {
                    conn.disconnect()
                }
            }
            onResult(result)
        }
    }

    fun sendMessage(
        reqId: Int,
        sender: String,
        text: String,
        timeoutMs: Int = 3500,
        onResult: (Result<String>) -> Unit
    ) {
        thread {
            val urlString = "http://$rigHostIp:$port/msg"
            val payload = JSONObject().apply {
                put("req_id", reqId)
                put("sender", sender)
                put("text", text)
                put("timestamp", System.currentTimeMillis())
            }.toString()

            val result = runCatching {
                val conn = URL(urlString).openConnection() as HttpURLConnection
                conn.connectTimeout = timeoutMs
                conn.readTimeout = timeoutMs
                conn.requestMethod = "POST"
                conn.doOutput = true
                conn.setRequestProperty("Content-Type", "application/json; charset=utf-8")

                try {
                    OutputStreamWriter(conn.outputStream, "UTF-8").use { writer ->
                        writer.write(payload)
                        writer.flush()
                    }
                    conn.inputStream.bufferedReader().use { it.readText() }
                } finally {
                    conn.disconnect()
                }
            }
            onResult(result)
        }
    }

    fun pollInbox(
        sinceId: Int,
        timeoutMs: Int = 2500,
        onResult: (Result<List<InboxItem>>) -> Unit
    ) {
        thread {
            val urlString = "http://$rigHostIp:$port/inbox?since=$sinceId"
            val result = runCatching {
                val conn = URL(urlString).openConnection() as HttpURLConnection
                conn.connectTimeout = timeoutMs
                conn.readTimeout = timeoutMs
                conn.requestMethod = "GET"
                val raw = try {
                    conn.inputStream.bufferedReader().use { it.readText() }
                } finally {
                    conn.disconnect()
                }

                val list = mutableListOf<InboxItem>()
                val array = JSONArray(raw)
                for (i in 0 until array.length()) {
                    val obj = array.getJSONObject(i)
                    list.add(
                        InboxItem(
                            id = obj.optInt("id", 0),
                            sender = obj.optString("sender", "RIG"),
                            text = obj.optString("text", ""),
                            timestamp = obj.optLong("timestamp", System.currentTimeMillis())
                        )
                    )
                }
                list.toList()
            }
            onResult(result)
        }
    }
}
