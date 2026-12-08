package com.example.pregnancy_care

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.GregorianCalendar
import java.util.Locale
import java.util.TimeZone

class PregnancyHomeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { appWidgetId ->
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val MILLIS_PER_DAY = 86_400_000L

        fun updateWidget(context: Context, manager: AppWidgetManager, widgetId: Int) {
            val views = RemoteViews(context.packageName, R.layout.pregnancy_home_widget)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val openAppIntent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                openAppIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            val hasProfile = prefs.getBoolean("flutter.widget_has_profile", false)
            if (!hasProfile) {
                views.setTextViewText(R.id.widget_heading, "মা ও শিশু")
                views.setTextViewText(R.id.widget_pregnancy_age, "অ্যাপ খুলে সেটআপ করুন")
                views.setTextViewText(R.id.widget_pregnancy_week, "")
                views.setTextViewText(R.id.widget_edd, "")
                views.setViewVisibility(R.id.widget_appointment, View.GONE)
                views.setImageViewResource(R.id.widget_baby_image, R.drawable.widget_baby_placeholder)
                manager.updateAppWidget(widgetId, views)
                return
            }

            // shared_preferences stores Dart int values as Android Long values.
            // Read as Number to safely support Long (and older Integer) entries.
            val lmpYear = readInt(prefs, "flutter.widget_lmp_year")
            val lmpMonth = readInt(prefs, "flutter.widget_lmp_month")
            val lmpDay = readInt(prefs, "flutter.widget_lmp_day")
            val eddYear = readInt(prefs, "flutter.widget_edd_year")
            val eddMonth = readInt(prefs, "flutter.widget_edd_month")
            val eddDay = readInt(prefs, "flutter.widget_edd_day")

            if (lmpYear <= 0 || lmpMonth !in 1..12 || lmpDay !in 1..31) {
                views.setTextViewText(R.id.widget_pregnancy_age, "তথ্য পাওয়া যায়নি")
                views.setViewVisibility(R.id.widget_appointment, View.GONE)
                manager.updateAppWidget(widgetId, views)
                return
            }

            val today = Calendar.getInstance()
            val elapsedDays = (utcDay(today.get(Calendar.YEAR), today.get(Calendar.MONTH) + 1, today.get(Calendar.DAY_OF_MONTH)) -
                utcDay(lmpYear, lmpMonth, lmpDay)).toInt().coerceAtLeast(0)
            val completedWeeks = elapsedDays / 7
            val dayInWeek = elapsedDays % 7
            val completedMonths = elapsedDays / 28
            val dayInMonth = elapsedDays % 28
            val monthLabel = if (completedMonths == 0) "১ম মাস" else "${bn(completedMonths)} মাস"
            val guideWeek = (completedWeeks + 1).coerceIn(1, 40)

            views.setTextViewText(
                R.id.widget_pregnancy_age,
                "প্রায় $monthLabel ${bn(dayInMonth)} দিন"
            )
            views.setTextViewText(
                R.id.widget_pregnancy_week,
                "${bn(completedWeeks)} সপ্তাহ ${bn(dayInWeek)} দিন"
            )
            views.setTextViewText(R.id.widget_heading, "আমাদের ছোট্ট অতিথি")

            if (eddYear > 0 && eddMonth in 1..12 && eddDay in 1..31) {
                val dueDate = GregorianCalendar(eddYear, eddMonth - 1, eddDay).time
                val dateText = SimpleDateFormat("dd MMM yyyy", Locale("bn", "BD")).format(dueDate)
                views.setTextViewText(R.id.widget_edd, "সম্ভাব্য প্রসব: ${bn(dateText)}")
            } else {
                views.setTextViewText(R.id.widget_edd, "সম্ভাব্য প্রসবের তারিখ নেই")
            }

            val appointmentJson = prefs.getString("flutter.widget_appointments_json", "[]") ?: "[]"
            val nowMillis = System.currentTimeMillis()
            var nextAppointmentMillis = 0L
            try {
                val appointments = JSONArray(appointmentJson)
                for (index in 0 until appointments.length()) {
                    val timestamp = appointments.optJSONObject(index)?.optLong("timestamp", 0L) ?: 0L
                    if (timestamp > nowMillis && (nextAppointmentMillis == 0L || timestamp < nextAppointmentMillis)) {
                        nextAppointmentMillis = timestamp
                    }
                }
            } catch (_: Exception) {
                nextAppointmentMillis = 0L
            }
            if (nextAppointmentMillis > 0L) {
                val appointmentDate = SimpleDateFormat("dd MMM", Locale("bn", "BD")).format(Date(nextAppointmentMillis))
                views.setTextViewText(R.id.widget_appointment, "ডাক্তার: ${bn(appointmentDate)}")
                views.setViewVisibility(R.id.widget_appointment, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_appointment, View.GONE)
            }

            val suffix = if (guideWeek in 3..20) "-white" else ""
            val imagePath = "flutter_assets/assets/images/baby/foetus/week-$guideWeek-pregnancy-foetus$suffix.png"
            try {
                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                context.assets.open(imagePath).use { stream ->
                    BitmapFactory.decodeStream(stream, null, bounds)
                }
                val options = BitmapFactory.Options().apply {
                    inSampleSize = sampleSize(bounds.outWidth, bounds.outHeight, 256, 256)
                }
                val bitmap = context.assets.open(imagePath).use { stream ->
                    BitmapFactory.decodeStream(stream, null, options)
                }
                if (bitmap != null) views.setImageViewBitmap(R.id.widget_baby_image, bitmap)
            } catch (_: Exception) {
                views.setImageViewResource(R.id.widget_baby_image, R.drawable.widget_baby_placeholder)
            }

            manager.updateAppWidget(widgetId, views)
        }

        private fun readInt(prefs: android.content.SharedPreferences, key: String): Int {
            return (prefs.all[key] as? Number)?.toInt() ?: 0
        }

        private fun sampleSize(width: Int, height: Int, targetWidth: Int, targetHeight: Int): Int {
            var sample = 1
            if (height > targetHeight || width > targetWidth) {
                val halfHeight = height / 2
                val halfWidth = width / 2
                while (halfHeight / sample >= targetHeight && halfWidth / sample >= targetWidth) {
                    sample *= 2
                }
            }
            return sample.coerceAtLeast(1)
        }

        private fun utcDay(year: Int, month: Int, day: Int): Long {
            val calendar = GregorianCalendar(TimeZone.getTimeZone("UTC"), Locale.US)
            calendar.clear()
            calendar.set(year, month - 1, day, 12, 0, 0)
            return calendar.timeInMillis / MILLIS_PER_DAY
        }

        private fun bn(value: Any): String {
            val digits = charArrayOf('০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯')
            return value.toString().map { char ->
                if (char in '0'..'9') digits[char - '0'] else char
            }.joinToString("")
        }
    }
}
