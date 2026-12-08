package com.example.pregnancy_care

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.pregnancy_care/pregnancy_widget"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidget" -> {
                    try {
                        val manager = AppWidgetManager.getInstance(this)
                        val provider = ComponentName(this, PregnancyHomeWidgetProvider::class.java)
                        val widgetIds = manager.getAppWidgetIds(provider)
                        widgetIds.forEach { widgetId ->
                            PregnancyHomeWidgetProvider.updateWidget(this, manager, widgetId)
                        }
                        result.success(true)
                    } catch (error: Exception) {
                        result.error("WIDGET_UPDATE_FAILED", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
