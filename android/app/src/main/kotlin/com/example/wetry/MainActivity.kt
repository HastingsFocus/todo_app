package com.example.wetry

import android.app.AlarmManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.wetry/alarms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "canScheduleExactAlarms" -> {
                    val alarmManager = applicationContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        try {
                            val can = alarmManager.canScheduleExactAlarms()
                            result.success(can)
                        } catch (e: Exception) {
                            result.error("ERROR", "Exception checking exact alarms: ${e.message}", null)
                        }
                    } else {
                        // Before API 31 it's allowed by default
                        result.success(true)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
