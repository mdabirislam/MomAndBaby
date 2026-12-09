package com.example.pregnancy_care

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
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
                views.setImageViewResource(R.id.widget_baby_image, R.drawable.widget_pregnant_woman)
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

            // Validate the stored LMP as a real Gregorian calendar date (e.g. reject 31 February).
            val lmpCalendar = GregorianCalendar(TimeZone.getTimeZone("UTC"), Locale.US).apply {
                isLenient = false
                clear()
                set(lmpYear, lmpMonth - 1, lmpDay, 12, 0, 0)
            }
            val lmpMillis = try {
                lmpCalendar.timeInMillis
            } catch (_: IllegalArgumentException) {
                0L
            }
            if (lmpYear <= 0 || lmpMonth !in 1..12 || lmpDay !in 1..31 || lmpMillis == 0L) {
                views.setTextViewText(R.id.widget_pregnancy_age, "তথ্য পাওয়া যায়নি")
                views.setTextViewText(R.id.widget_pregnancy_week, "")
                views.setViewVisibility(R.id.widget_appointment, View.GONE)
                manager.updateAppWidget(widgetId, views)
                return
            }

            val today = Calendar.getInstance()
            val todayYear = today.get(Calendar.YEAR)
            val todayMonth = today.get(Calendar.MONTH) + 1
            val todayDay = today.get(Calendar.DAY_OF_MONTH)
            val lmpDayNumber = lmpMillis / MILLIS_PER_DAY
            val todayDayNumber = utcDay(todayYear, todayMonth, todayDay)
            val elapsedDays = (todayDayNumber - lmpDayNumber).toInt().coerceAtLeast(0)
            val completedWeeks = elapsedDays / 7
            val dayInWeek = elapsedDays % 7

            // Completed calendar months, not 28-day approximations. Calendar.add handles
            // month lengths and Gregorian leap years; every candidate is calculated from
            // the original LMP so a Jan-31 anchor does not drift after February.
            var completedMonths = ((todayYear - lmpYear) * 12 + (todayMonth - lmpMonth)).coerceAtLeast(0)
            fun lmpAnniversary(monthOffset: Int): Long {
                val anniversary = GregorianCalendar(TimeZone.getTimeZone("UTC"), Locale.US).apply {
                    isLenient = false
                    clear()
                    set(lmpYear, lmpMonth - 1, lmpDay, 12, 0, 0)
                    add(Calendar.MONTH, monthOffset)
                }
                return anniversary.timeInMillis / MILLIS_PER_DAY
            }
            while (completedMonths > 0 && lmpAnniversary(completedMonths) > todayDayNumber) {
                completedMonths--
            }
            val monthAnniversaryDay = lmpAnniversary(completedMonths)
            val dayInMonth = (todayDayNumber - monthAnniversaryDay).toInt().coerceAtLeast(0)
            val monthText = when {
                completedMonths == 0 && dayInMonth > 0 -> "${bn(dayInMonth)} দিন"
                dayInMonth == 0 -> "${bn(completedMonths)} মাস"
                else -> "${bn(completedMonths)} মাস ${bn(dayInMonth)} দিন"
            }

            views.setTextViewText(R.id.widget_pregnancy_age, monthText)
            views.setTextViewText(
                R.id.widget_pregnancy_week,
                "${bn(completedWeeks)} সপ্তাহ ${bn(dayInWeek)} দিন"
            )
            views.setTextViewText(R.id.widget_heading, "গর্ভকাল")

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

            // The widget uses a dedicated lightweight illustration instead of a changing foetus image.
            views.setImageViewResource(R.id.widget_baby_image, R.drawable.widget_pregnant_woman)

            manager.updateAppWidget(widgetId, views)
        }

        private fun readInt(prefs: android.content.SharedPreferences, key: String): Int {
            return (prefs.all[key] as? Number)?.toInt() ?: 0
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
